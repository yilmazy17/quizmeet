import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/domain/quiz_language.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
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
        final categoriesById = {for (final c in state.categories) c.id: c};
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
              _LanguageSelector(
                language: state.draft.language,
                locked: state.draft.questions.isNotEmpty,
                onChanged: (language) => context.read<QuizBuilderBloc>().add(
                  QuizBuilderLanguageChanged(language),
                ),
              ),
              if (state.draft.questions.isNotEmpty) ...[
                const SizedBox(height: 14),
                _PreviousSlotsList(
                  questions: state.draft.questions,
                  categoriesById: categoriesById,
                  locale: locale,
                  onEdit: (localId) => context.read<QuizBuilderBloc>().add(
                    QuizBuilderSlotEditRequested(localId),
                  ),
                ),
              ],
              const SizedBox(height: 18),
            ],
            Expanded(
              child: ListView(
                children: [
                  _QuizBuilderDropdown(
                    key: const ValueKey('category-dropdown'),
                    value: state.pendingCategoryId,
                    hint: l10n.quizBuilderCategoryDropdownHint,
                    leadingIcon: Icons.category_rounded,
                    options: [
                      for (final category in state.categories)
                        _DropdownOption(
                          value: category.id,
                          label: category.localizedName(locale),
                          trailing: selectedIds.contains(category.id)
                              ? Icons.check_circle_rounded
                              : null,
                        ),
                    ],
                    onChanged: (categoryId) {
                      if (categoryId == null) return;
                      context.read<QuizBuilderBloc>().add(
                        QuizBuilderPendingCategoryChosen(categoryId),
                      );
                    },
                  ),
                  if (state.pendingCategoryId != null) ...[
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SizeTransition(
                            sizeFactor: animation,
                            axisAlignment: -1,
                            child: child,
                          ),
                        ),
                        child: loadingSubcategories
                            ? const SizedBox(
                                key: ValueKey('subcategory-loading'),
                                height: 42,
                                child: AppLoadingIndicator(),
                              )
                            : subcategories.isEmpty
                            ? const SizedBox.shrink()
                            : _QuizBuilderDropdown(
                                key: ValueKey(
                                  'subcategory-${state.pendingCategoryId}',
                                ),
                                value: state.pendingSubcategoryId,
                                hint: l10n.quizBuilderSubcategoryDropdownHint,
                                leadingIcon: Icons.tune_rounded,
                                includeEmptyOption: true,
                                options: [
                                  for (final subcategory in subcategories)
                                    _DropdownOption(
                                      value: subcategory.id,
                                      label: subcategory.localizedName(locale),
                                    ),
                                ],
                                onChanged: (subcategoryId) =>
                                    context.read<QuizBuilderBloc>().add(
                                      QuizBuilderPendingSubcategoryChosen(
                                        subcategoryId,
                                      ),
                                    ),
                              ),
                      ),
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
            // Editing an earlier slot always allows cancelling back to
            // review. A brand-new slot only allows it once the minimum is
            // already met — that's exactly "add another question" from
            // review, which the user should be able to back out of; the
            // mandatory first 5 slots have no review step to cancel to yet.
            if (state.editingLocalId != null ||
                state.draft.hasMinimumQuestions) ...[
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

/// The quiz's language, picked once for the whole draft. Once the first
/// question is saved, tapping the other language asks for confirmation —
/// switching wipes every question already written (they'd be in the wrong
/// language) and restarts the draft from scratch.
class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({
    required this.language,
    required this.locked,
    required this.onChanged,
  });

  final QuizLanguage language;
  final bool locked;
  final ValueChanged<QuizLanguage> onChanged;

  Future<void> _handleTap(BuildContext context, QuizLanguage tapped) async {
    if (tapped == language) return;
    if (!locked) {
      onChanged(tapped);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.quizBuilderLanguageResetTitle),
        content: Text(l10n.quizBuilderLanguageResetMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.quizBuilderLanguageResetConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed == true) onChanged(tapped);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.quizLanguageLabel,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: brand.muted),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            AppChip(
              label: l10n.quizLanguageTurkish,
              selected: language == QuizLanguage.turkish,
              onTap: () => _handleTap(context, QuizLanguage.turkish),
            ),
            const SizedBox(width: 8),
            AppChip(
              label: l10n.quizLanguageEnglish,
              selected: language == QuizLanguage.english,
              onTap: () => _handleTap(context, QuizLanguage.english),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          locked ? l10n.quizBuilderLanguageLockedHint : l10n.quizLanguageHelper,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: brand.muted),
        ),
      ],
    );
  }
}

class _DropdownOption {
  const _DropdownOption({
    required this.value,
    required this.label,
    this.trailing,
  });

  final String value;
  final String label;
  final IconData? trailing;
}

class _QuizBuilderDropdown extends StatefulWidget {
  const _QuizBuilderDropdown({
    super.key,
    required this.value,
    required this.hint,
    required this.leadingIcon,
    required this.options,
    required this.onChanged,
    this.includeEmptyOption = false,
  });

  final String? value;
  final String hint;
  final IconData leadingIcon;
  final List<_DropdownOption> options;
  final ValueChanged<String?> onChanged;
  final bool includeEmptyOption;

  @override
  State<_QuizBuilderDropdown> createState() => _QuizBuilderDropdownState();
}

class _QuizBuilderDropdownState extends State<_QuizBuilderDropdown> {
  static const _emptyValue = '__quizmeet_empty__';
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.quizmeetColors;
    final selected = widget.options.cast<_DropdownOption?>().firstWhere(
      (option) => option?.value == widget.value,
      orElse: () => null,
    );

    return PopupMenuButton<String>(
      initialValue:
          widget.value ?? (widget.includeEmptyOption ? _emptyValue : null),
      onOpened: () => setState(() => _isOpen = true),
      onCanceled: () => setState(() => _isOpen = false),
      onSelected: (value) {
        setState(() => _isOpen = false);
        widget.onChanged(value == _emptyValue ? null : value);
      },
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      elevation: 8,
      color: brand.elevatedSurface,
      surfaceTintColor: Colors.transparent,
      constraints: const BoxConstraints(minWidth: 260, maxHeight: 360),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.card,
        side: BorderSide(color: brand.border),
      ),
      itemBuilder: (context) => [
        if (widget.includeEmptyOption)
          _menuItem(
            context,
            value: _emptyValue,
            label: widget.hint,
            muted: true,
          ),
        for (final option in widget.options)
          _menuItem(
            context,
            value: option.value,
            label: option.label,
            trailing: option.trailing,
          ),
      ],
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: _isOpen ? brand.tintedSurface : brand.elevatedSurface,
          borderRadius: AppRadii.input,
          border: Border.all(
            color: _isOpen ? theme.colorScheme.primary : brand.border,
            width: 1.5,
          ),
          boxShadow: _isOpen
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: .12),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              widget.leadingIcon,
              size: 20,
              color: selected == null ? brand.muted : theme.colorScheme.primary,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Text(
                  selected?.label ?? widget.hint,
                  key: ValueKey(selected?.value),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: selected == null
                        ? brand.muted
                        : theme.colorScheme.onSurface,
                    fontWeight: selected == null
                        ? FontWeight.w500
                        : FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedRotation(
              turns: _isOpen ? .5 : 0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: _isOpen ? theme.colorScheme.primary : brand.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(
    BuildContext context, {
    required String value,
    required String label,
    IconData? trailing,
    bool muted = false,
  }) {
    final theme = Theme.of(context);
    final brand = context.quizmeetColors;
    final selectedValue =
        widget.value ?? (widget.includeEmptyOption ? _emptyValue : null);
    final isSelected = selectedValue == value;

    return PopupMenuItem<String>(
      value: value,
      height: 42,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: muted ? brand.muted : null,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (trailing != null || isSelected) ...[
            const SizedBox(width: 12),
            Icon(
              isSelected ? Icons.check_rounded : trailing,
              size: 19,
              color: isSelected ? theme.colorScheme.primary : brand.gold,
            ),
          ],
        ],
      ),
    );
  }
}

/// Quick access back to any already-saved slot, tappable even before the
/// minimum of 5 questions is reached — without this, the only way back to
/// an earlier slot was via the review step, which isn't reachable yet.
class _PreviousSlotsList extends StatelessWidget {
  const _PreviousSlotsList({
    required this.questions,
    required this.categoriesById,
    required this.locale,
    required this.onEdit,
  });

  final List<QuizQuestionDraft> questions;
  final Map<String, Category> categoriesById;
  final String locale;
  final ValueChanged<String> onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.quizBuilderPreviousQuestionsLabel,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: brand.muted),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: questions.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final question = questions[index];
              final categoryName =
                  categoriesById[question.categoryId]?.localizedName(locale) ??
                  question.categoryId;
              return AppChip(
                label: '${index + 1}. $categoryName',
                selected: false,
                onTap: () => onEdit(question.localId),
              );
            },
          ),
        ),
      ],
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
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
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: (_) => onChanged(),
            ),
          ),
        ],
      ),
    );
  }
}
