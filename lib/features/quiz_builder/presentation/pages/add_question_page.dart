import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../core/di/injector.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../domain/entities/quiz_draft.dart';
import '../../data/onboarding_tutorial_service.dart';
import '../../domain/entities/onboarding_tutorial_content.dart';
import '../../domain/entities/seed_question_suggestion.dart';
import '../bloc/quiz_builder_bloc.dart';
import '../bloc/quiz_builder_event.dart';
import '../bloc/quiz_builder_state.dart';
import '../widgets/onboarding_tutorial_sheet.dart';

/// `3.3 Soru Ekle`. Pushed on top of the quiz builder shell, sharing the
/// same [QuizBuilderBloc] instance so a saved question lands straight back
/// in the shared draft.
class AddQuestionPage extends StatefulWidget {
  const AddQuestionPage({
    super.key,
    required this.categorySelection,
    required this.categoryDisplayName,
    this.existingQuestion,
    this.tutorialsEnabled = false,
  });

  final QuizCategorySelection categorySelection;
  final String categoryDisplayName;
  final bool tutorialsEnabled;

  /// When set, the page edits this question in place (same `localId`)
  /// instead of adding a new one — see `CategoryQuestionsReviewPage`, which
  /// pushes this on tapping an already-added question.
  final QuizQuestionDraft? existingQuestion;

  @override
  State<AddQuestionPage> createState() => _AddQuestionPageState();
}

class _AddQuestionPageState extends State<AddQuestionPage> {
  late final TextEditingController _questionController;
  late final List<TextEditingController> _optionControllers;
  late int _correctIndex;
  int _suggestionCursor = -1;
  bool _requestedSuggestions = false;

  bool get _isEditing => widget.existingQuestion != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingQuestion;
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _showTutorial());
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Editing an existing question pre-fills from it — don't fetch/auto-fill
    // a random seed suggestion on top of what the user already wrote.
    if (!_requestedSuggestions && !_isEditing) {
      _requestedSuggestions = true;
      _requestSuggestions();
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

  void _requestSuggestions() {
    context.read<QuizBuilderBloc>().add(
      QuizBuilderSeedSuggestionsRequested(
        categoryId: widget.categorySelection.categoryId,
        subcategoryId: widget.categorySelection.subcategoryId,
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

  bool get _canSave =>
      _questionController.text.trim().isNotEmpty &&
      _optionControllers.every((c) => c.text.trim().isNotEmpty);

  void _save({required bool addAnother}) {
    final question = QuizQuestionDraft(
      localId: widget.existingQuestion?.localId ?? UniqueKey().toString(),
      categoryId: widget.categorySelection.categoryId,
      subcategoryId: widget.categorySelection.subcategoryId,
      questionText: _questionController.text.trim(),
      options: _optionControllers.map((c) => c.text.trim()).toList(),
      correctOptionIndex: _correctIndex,
    );
    context.read<QuizBuilderBloc>().add(
      _isEditing
          ? QuizBuilderQuestionUpdated(question)
          : QuizBuilderQuestionAdded(question),
    );

    if (!addAnother) {
      Navigator.of(context).pop();
      return;
    }

    _questionController.clear();
    for (final controller in _optionControllers) {
      controller.clear();
    }
    setState(() {
      _correctIndex = 0;
      _suggestionCursor = -1;
    });
    _requestSuggestions();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? l10n.editQuestionPageTitle : l10n.addQuestionPageTitle,
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<QuizBuilderBloc, QuizBuilderState>(
          listenWhen: (previous, current) =>
              previous.seedSuggestions.isEmpty &&
              current.seedSuggestions.isNotEmpty,
          listener: (context, state) {
            if (_suggestionCursor != -1) return;
            _suggestionCursor = 0;
            _applySuggestion(state.seedSuggestions[0]);
          },
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: brand.tintedSurface,
                      borderRadius: AppRadii.pill,
                    ),
                    child: Text(
                      widget.categoryDisplayName.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.secondary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.06,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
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
                  const SizedBox(height: 6),
                  Expanded(
                    child: ListView.separated(
                      itemCount: _optionControllers.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 9),
                      itemBuilder: (context, index) => _OptionEditor(
                        controller: _optionControllers[index],
                        letter: String.fromCharCode(65 + index),
                        selected: _correctIndex == index,
                        onSelected: () => setState(() => _correctIndex = index),
                        onChanged: () => setState(() {}),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.markCorrectAnswerHint,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: brand.muted),
                  ),
                  const SizedBox(height: 14),
                  AppPrimaryButton(
                    label: l10n.saveQuestionAction,
                    onPressed: _canSave ? () => _save(addAnother: false) : null,
                  ),
                  if (!_isEditing) ...[
                    const SizedBox(height: 9),
                    AppSecondaryButton(
                      label: l10n.saveAndAddAnotherAction(
                        widget.categoryDisplayName,
                      ),
                      onPressed: _canSave
                          ? () => _save(addAnother: true)
                          : null,
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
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
