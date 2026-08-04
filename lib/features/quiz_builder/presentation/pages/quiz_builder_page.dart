import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app_gate_cubit.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../bloc/quiz_builder_bloc.dart';
import '../bloc/quiz_builder_event.dart';
import '../bloc/quiz_builder_state.dart';
import '../../data/onboarding_tutorial_service.dart';
import '../../domain/entities/onboarding_tutorial_content.dart';
import '../widgets/category_list_step.dart';
import '../widgets/category_selection_step.dart';
import '../widgets/onboarding_tutorial_sheet.dart';
import '../widgets/threshold_review_step.dart';

/// `3. Quiz Oluşturma` in the design system: category selection ->
/// category/question overview -> threshold & publish. One `QuizBuilderBloc`
/// for the whole flow; `3.3 Soru Ekle` is a separate pushed page (see
/// `AddQuestionPage`) sharing the same bloc instance.
class QuizBuilderPage extends StatelessWidget {
  const QuizBuilderPage({super.key, this.onPublished, this.editingQuizId});

  /// Called once the quiz is published, right before popping back (if this
  /// page was pushed, e.g. from My Quizzes' "create a new quiz"/"edit" —
  /// null/no-op when reached via the onboarding gate route, which is the
  /// root of its own navigation stack and has nothing to pop to).
  final VoidCallback? onPublished;

  /// When set, loads this existing quiz's data into the builder instead of
  /// starting from an empty draft — see My Quizzes' "Edit" action.
  final String? editingQuizId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<QuizBuilderBloc>()
            ..add(QuizBuilderStarted(editingQuizId: editingQuizId)),
      child: _QuizBuilderView(
        onPublished: onPublished,
        tutorialsEnabled: editingQuizId == null && onPublished == null,
      ),
    );
  }
}

class _QuizBuilderView extends StatefulWidget {
  const _QuizBuilderView({this.onPublished, required this.tutorialsEnabled});

  final VoidCallback? onPublished;
  final bool tutorialsEnabled;

  @override
  State<_QuizBuilderView> createState() => _QuizBuilderViewState();
}

class _QuizBuilderViewState extends State<_QuizBuilderView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showTutorial(OnboardingTutorialStep.categorySelection);
    });
  }

  Future<void> _showTutorial(OnboardingTutorialStep step) async {
    if (!widget.tutorialsEnabled ||
        !sl.isRegistered<OnboardingTutorialService>()) {
      return;
    }
    final service = sl<OnboardingTutorialService>();
    if (!service.markForDisplay(step)) return;
    final languageCode = Localizations.localeOf(context).languageCode;
    final content = await service.contentFor(step, languageCode);
    if (!mounted || content == null) return;
    await OnboardingTutorialSheet.show(context, content);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    // Reached via the onboarding gate route, there's nothing to pop to (it's
    // the root of its own navigation stack) — only show a back button when
    // this was pushed on top of something else (e.g. from My Quizzes).
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      appBar: canPop ? AppBar() : null,
      body: SafeArea(
        child: BlocConsumer<QuizBuilderBloc, QuizBuilderState>(
          listenWhen: (previous, current) =>
              previous.step != current.step ||
              current.actionFailure != null ||
              (current.isComplete && !previous.isComplete),
          listener: (context, state) {
            _showTutorial(switch (state.step) {
              QuizBuilderStep.categorySelection =>
                OnboardingTutorialStep.categorySelection,
              QuizBuilderStep.categoryList =>
                OnboardingTutorialStep.categoryList,
              QuizBuilderStep.review => OnboardingTutorialStep.thresholdReview,
            });
            if (state.isComplete) {
              context.read<AppGateCubit>().refresh();
              widget.onPublished?.call();
              if (Navigator.of(context).canPop()) Navigator.of(context).pop();
              return;
            }
            if (state.actionFailure != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.genericErrorTitle)));
            }
          },
          builder: (context, state) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 40,
                            child:
                                state.step != QuizBuilderStep.categorySelection
                                ? IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: () =>
                                        context.read<QuizBuilderBloc>().add(
                                          const QuizBuilderStepBackRequested(),
                                        ),
                                    icon: const Icon(
                                      Icons.arrow_back_ios_new,
                                      size: 16,
                                    ),
                                  )
                                : null,
                          ),
                          Expanded(
                            child: Text(
                              _subtitleFor(state, l10n),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: brand.muted),
                            ),
                          ),
                          const SizedBox(width: 40),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _titleFor(state.step, l10n),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (state.step == QuizBuilderStep.categoryList) ...[
                        const SizedBox(height: 4),
                        Text(
                          l10n.quizBuilderStep2Subtitle,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: brand.muted),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: switch (state.step) {
                      QuizBuilderStep.categorySelection =>
                        const CategorySelectionStep(),
                      QuizBuilderStep.categoryList => CategoryListStep(
                        tutorialsEnabled: widget.tutorialsEnabled,
                      ),
                      QuizBuilderStep.review => const ThresholdReviewStep(),
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: _PrimaryAction(state: state),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _titleFor(QuizBuilderStep step, AppLocalizations l10n) =>
      switch (step) {
        QuizBuilderStep.categorySelection => l10n.quizBuilderStep1Title,
        QuizBuilderStep.categoryList => l10n.quizBuilderStep2Title,
        QuizBuilderStep.review => l10n.quizBuilderStep3Title,
      };

  String _subtitleFor(QuizBuilderState state, AppLocalizations l10n) =>
      switch (state.step) {
        QuizBuilderStep.categorySelection => l10n.quizBuilderSelectedCount(
          state.draft.categorySelections.length,
        ),
        QuizBuilderStep.categoryList => l10n.questionsAddedCount(
          state.draft.totalQuestionCount,
        ),
        QuizBuilderStep.review => l10n.totalQuestionsIndicator(
          state.draft.totalQuestionCount,
        ),
      };
}

class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({required this.state});

  final QuizBuilderState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<QuizBuilderBloc>();

    return switch (state.step) {
      QuizBuilderStep.categorySelection => AppPrimaryButton(
        label: l10n.continueAction,
        onPressed: state.canProceedFromCategorySelection
            ? () => bloc.add(const QuizBuilderStepNextRequested())
            : null,
      ),
      QuizBuilderStep.categoryList => AppPrimaryButton(
        label: l10n.continueAction,
        onPressed: state.canProceedFromCategoryList
            ? () => bloc.add(const QuizBuilderStepNextRequested())
            : null,
      ),
      QuizBuilderStep.review => AppPrimaryButton(
        label: l10n.publishQuizAction,
        isLoading: state.isPublishing,
        onPressed: () => bloc.add(const QuizBuilderPublishRequested()),
      ),
    };
  }
}
