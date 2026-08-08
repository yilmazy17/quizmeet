import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../../../shared/widgets/step_progress_bar.dart';
import '../../data/onboarding_tutorial_service.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/onboarding_tutorial_content.dart';
import '../../domain/entities/quiz_draft.dart';
import '../../domain/entities/seed_question_suggestion.dart';
import '../bloc/quiz_builder_bloc.dart';
import '../bloc/quiz_builder_event.dart';
import '../bloc/quiz_builder_state.dart';
import 'onboarding_tutorial_sheet.dart';

/// The combined interest+question step: pick a category (+ optional
/// subcategory) and write its question together, one interest slot at a
/// time — replaces the old two-step "pick 5 categories, then add
/// questions to each" flow. Also reused, in place, to edit an
/// already-saved slot from the review step (`state.editingLocalId`).
class InterestQuestionStep extends StatefulWidget {
  const InterestQuestionStep({super.key, this.tutorialsEnabled = false});

  final bool tutorialsEnabled;

  @override
  State<InterestQuestionStep> createState() => _InterestQuestionStepState();
}

class _InterestQuestionStepState extends State<InterestQuestionStep> {
  late final TextEditingController _questionController;
  late final List<TextEditingController> _optionControllers;
  late int _correctIndex;
  String? _suggestionsRequestedFor;

  bool get _isEditing =>
      context.read<QuizBuilderBloc>().state.editingLocalId != null;

  @override
  void initState() {
    super.initState();
    final state = context.read<QuizBuilderBloc>().state;
    final existing = state.editingLocalId == null
        ? null
        : state.draft.questions.firstWhere(
            (q) => q.localId == state.editingLocalId,
          );
    _questionController = TextEditingController(
      text: existing?.questionText ?? '',
    );
    _optionControllers = List.generate(
      3,
      (i) => TextEditingController(
        text: existing != null && i < existing.options.length
            ? existing.options[i]
            : '',
      ),
    );
    _correctIndex = existing?.correctOptionIndex ?? 0;
    if (existing == null && state.pendingCategoryId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _requestSuggestions(
          state.pendingCategoryId,
          state.pendingSubcategoryId,
        );
        _showTutorial();
      });
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _showTutorial() async {
    if (!widget.tutorialsEnabled ||
        !sl.isRegistered<OnboardingTutorialService>()) {
      return;
    }
    final service = sl<OnboardingTutorialService>();
    if (!service.markForDisplay(OnboardingTutorialStep.addQuestion)) return;
    final content = await service.contentFor(
      OnboardingTutorialStep.addQuestion,
      Localizations.localeOf(context).languageCode,
    );
    if (!mounted || content == null) return;
    await OnboardingTutorialSheet.show(context, content);
  }

  void _requestSuggestions(String? categoryId, String? subcategoryId) {
    if (categoryId == null || _isEditing) return;
    final key = '$categoryId|${subcategoryId ?? ''}';
    if (_suggestionsRequestedFor == key) return;
    _suggestionsRequestedFor = key;
    context.read<QuizBuilderBloc>().add(
      QuizBuilderSeedSuggestionsRequested(
        categoryId: categoryId,
        subcategoryId: subcategoryId,
        language: context.read<QuizBuilderBloc>().state.draft.language,
      ),
    );
  }

  void _applySuggestion(SeedQuestionSuggestion suggestion) {
    _questionController.text = suggestion.questionText;
    for (var i = 0; i < _optionControllers.length; i++) {
      _optionControllers[i].text = i < suggestion.options.length
          ? suggestion.options[i]
          : '';
    }
    setState(() => _correctIndex = 0);
  }

  bool _canSave(String? pendingCategoryId) =>
      pendingCategoryId != null &&
      _questionController.text.trim().isNotEmpty &&
      _optionControllers.every((c) => c.text.trim().isNotEmpty);

  void _save(QuizBuilderState state) {
    final categoryId = state.pendingCategoryId;
    if (categoryId == null) return;
    final question = QuizQuestionDraft(
      localId: state.editingLocalId ?? UniqueKey().toString(),
      categoryId: categoryId,
      subcategoryId: state.pendingSubcategoryId,
      questionText: _questionController.text.trim(),
      options: _optionControllers.map((c) => c.text.trim()).toList(),
      correctOptionIndex: _correctIndex,
    );
    context.read<QuizBuilderBloc>().add(
      state.editingLocalId == null
          ? QuizBuilderQuestionAdded(question)
          : QuizBuilderQuestionUpdated(question),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return BlocConsumer<QuizBuilderBloc, QuizBuilderState>(
      listenWhen: (previous, current) =>
          previous.pendingCategoryId != current.pendingCategoryId ||
          previous.pendingSubcategoryId != current.pendingSubcategoryId ||
          (previous.seedSuggestions.isEmpty &&
              current.seedSuggestions.isNotEmpty),
      listener: (context, state) {
        _requestSuggestions(
          state.pendingCategoryId,
          state.pendingSubcategoryId,
        );
        if (state.pendingCategoryId != null) _showTutorial();
        if (!_isEditing && state.seedSuggestions.isNotEmpty) {
          _applySuggestion(state.seedSuggestions.first);
        }
      },
      builder: (context, state) {
        final locale = state.draft.language.code;
        final selectedIds = <String>{
          for (final q in state.draft.questions)
            if (q.localId != state.editingLocalId) q.categoryId,
        };
        final subcategories = state.pendingCategoryId == null
            ? const <Subcategory>[]
            : state.subcategoriesByCategory[state.pendingCategoryId] ??
                  const [];
        final loadingSubcategories =
            state.loadingSubcategoriesFor == state.pendingCategoryId;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.editingLocalId == null) ...[
              StepProgressBar(
                current: state.draft.questions.length,
                total: kQuizCategoryCount,
              ),
              const SizedBox(height: 18),
            ],
            Expanded(
              child: ListView(
                children: [
                  DropdownButtonFormField<String>(
                    key: ValueKey(state.pendingCategoryId),
                    initialValue: state.pendingCategoryId,
                    isExpanded: true,
                    hint: Text(l10n.quizBuilderCategoryDropdownHint),
                    items: state.categories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(
                              selectedIds.contains(c.id)
                                  ? '${c.localizedName(locale)} ✓'
                                  : c.localizedName(locale),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (categoryId) {
                      if (categoryId == null) return;
                      context.read<QuizBuilderBloc>().add(
                        QuizBuilderPendingCategoryChosen(categoryId),
                      );
                    },
                  ),
                  if (state.pendingCategoryId != null) ...[
                    const SizedBox(height: 12),
                    loadingSubcategories
                        ? const AppLoadingIndicator()
                        : subcategories.isEmpty
                        ? const SizedBox.shrink()
                        : Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: subcategories.map((sub) {
                              final subSelected =
                                  state.pendingSubcategoryId == sub.id;
                              return AppChip(
                                label: sub.localizedName(locale),
                                selected: subSelected,
                                onTap: () =>
                                    context.read<QuizBuilderBloc>().add(
                                      QuizBuilderPendingSubcategoryChosen(
                                        subSelected ? null : sub.id,
                                      ),
                                    ),
                              );
                            }).toList(),
                          ),
                    const SizedBox(height: 18),
                    if (state.isLoadingSeedSuggestions)
                      const AppLoadingIndicator(),
                    TextField(
                      controller: _questionController,
                      maxLines: null,
                      minLines: 1,
                      style: Theme.of(context).textTheme.titleMedium,
                      decoration: InputDecoration(
                        hintText: l10n.questionTextLabel,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 9),
                    ...List.generate(_optionControllers.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: _OptionEditor(
                          controller: _optionControllers[index],
                          letter: String.fromCharCode(65 + index),
                          selected: _correctIndex == index,
                          onSelected: () =>
                              setState(() => _correctIndex = index),
                          onChanged: () => setState(() {}),
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    Text(
                      l10n.markCorrectAnswerHint,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: brand.muted),
                    ),
                  ] else ...[
                    const SizedBox(height: 40),
                    Center(
                      child: Text(
                        l10n.quizBuilderPickCategoryHint,
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: brand.muted),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppPrimaryButton(
              label: l10n.saveQuestionAction,
              onPressed: _canSave(state.pendingCategoryId)
                  ? () => _save(state)
                  : null,
            ),
            if (state.editingLocalId != null) ...[
              const SizedBox(height: 9),
              AppSecondaryButton(
                label: l10n.cancelAction,
                onPressed: () => context.read<QuizBuilderBloc>().add(
                  const QuizBuilderSlotEditCancelled(),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _OptionEditor extends StatelessWidget {
  const _OptionEditor({
    required this.controller,
    required this.letter,
    required this.selected,
    required this.onSelected,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String letter;
  final bool selected;
  final VoidCallback onSelected;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: brand.elevatedSurface,
        borderRadius: AppRadii.option,
        border: Border.all(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : brand.border,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onSelected,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: selected ? brand.gradient : null,
                color: selected ? null : brand.tintedSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                letter,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? brand.onGradient : brand.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: null,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
              ),
              onChanged: (_) => onChanged(),
            ),
          ),
        ],
      ),
    );
  }
}
