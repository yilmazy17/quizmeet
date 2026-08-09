import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app_gate_cubit.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../bloc/quiz_builder_bloc.dart';
import '../bloc/quiz_builder_event.dart';
import '../bloc/quiz_builder_state.dart';
import '../../data/onboarding_tutorial_service.dart';
import '../../domain/entities/onboarding_tutorial_content.dart';
import '../../domain/entities/quiz_draft.dart';
import '../widgets/interest_question_step.dart';
import '../widgets/onboarding_tutorial_sheet.dart';
import '../widgets/threshold_review_step.dart';

/// `3. Quiz Oluşturma` in the design system: add each interest+question
/// together, one at a time (5x) -> threshold & publish. One
/// `QuizBuilderBloc` for the whole flow, including editing an already-saved
/// slot from the review step (see `InterestQuestionStep`).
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
      _showTutorial(OnboardingTutorialStep.addQuestion);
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
        child: MultiBlocListener(
          listeners: [
            // Each concern below has its own precise, edge-triggered
            // listenWhen. They used to be OR'd into one shared listener
            // whose body re-checked raw state values instead of "did my
            // condition just become true" — so e.g. clicking "Add another
            // question" or "Cancel" (which only changes `step`) still
            // re-ran the whole listener body, and since flags like
            // `minThresholdWarningShown` stay true forever by design, its
            // SnackBar kept reappearing on every unrelated step change.
            // Splitting into separate listeners means each one only fires
            // for its own transition.
            BlocListener<QuizBuilderBloc, QuizBuilderState>(
              listenWhen: (previous, current) => previous.step != current.step,
              listener: (context, state) {
                _showTutorial(switch (state.step) {
                  QuizBuilderStep.interestQuestion =>
                    OnboardingTutorialStep.addQuestion,
                  QuizBuilderStep.review =>
                    OnboardingTutorialStep.thresholdReview,
                });
              },
            ),
            BlocListener<QuizBuilderBloc, QuizBuilderState>(
              listenWhen: (previous, current) =>
                  current.isComplete && !previous.isComplete,
              listener: (context, state) {
                context.read<AppGateCubit>().refresh();
                widget.onPublished?.call();
                if (Navigator.of(context).canPop()) Navigator.of(context).pop();
              },
            ),
            BlocListener<QuizBuilderBloc, QuizBuilderState>(
              listenWhen: (previous, current) =>
                  current.actionFailure != null &&
                  current.actionFailure != previous.actionFailure,
              listener: (context, state) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text(l10n.genericErrorTitle)),
                  );
              },
            ),
            BlocListener<QuizBuilderBloc, QuizBuilderState>(
              listenWhen: (previous, current) =>
                  !previous.minThresholdWarningShown &&
                  current.minThresholdWarningShown,
              listener: (context, state) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n.quizBuilderMinThresholdWarning(
                          minRecommendedThreshold(
                            state.draft.totalQuestionCount,
                          ),
                          state.draft.totalQuestionCount,
                        ),
                      ),
                    ),
                  );
              },
            ),
          ],
          child: BlocBuilder<QuizBuilderBloc, QuizBuilderState>(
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
                            const SizedBox(width: 40),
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
                        if (state.step == QuizBuilderStep.interestQuestion &&
                            state.editingLocalId == null) ...[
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
                        QuizBuilderStep.interestQuestion =>
                          InterestQuestionStep(
                            key: ValueKey(
                              state.editingLocalId ??
                                  'slot-${state.draft.questions.length}',
                            ),
                            tutorialsEnabled: widget.tutorialsEnabled,
                          ),
                        QuizBuilderStep.review => const ThresholdReviewStep(),
                      },
                    ),
                  ),
                  if (state.step == QuizBuilderStep.review)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                      child: _ReviewFooter(state: state),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String _titleFor(QuizBuilderStep step, AppLocalizations l10n) =>
      switch (step) {
        QuizBuilderStep.interestQuestion => l10n.quizBuilderStep1Title,
        QuizBuilderStep.review => l10n.quizBuilderStep3Title,
      };

  String _subtitleFor(QuizBuilderState state, AppLocalizations l10n) =>
      switch (state.step) {
        QuizBuilderStep.interestQuestion => l10n.quizBuilderSelectedCount(
          state.draft.questions.length,
        ),
        QuizBuilderStep.review => l10n.totalQuestionsIndicator(
          state.draft.totalQuestionCount,
        ),
      };
}

/// Only ever built for [QuizBuilderStep.review] — the interest+question
/// step has its own save/cancel buttons built into `InterestQuestionStep`.
/// Fixed above the scrollable question list so both actions stay reachable
/// without scrolling.
class _ReviewFooter extends StatelessWidget {
  const _ReviewFooter({required this.state});

  final QuizBuilderState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<QuizBuilderBloc>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!state.draft.hasMaximumQuestions) ...[
          AppSecondaryButton(
            label: l10n.addAnotherQuestionAction,
            onPressed: () =>
                bloc.add(const QuizBuilderAddAnotherQuestionRequested()),
          ),
          const SizedBox(height: 9),
        ],
        AppPrimaryButton(
          label: l10n.publishQuizAction,
          isLoading: state.isPublishing,
          onPressed: () => bloc.add(const QuizBuilderPublishRequested()),
        ),
      ],
    );
  }
}
