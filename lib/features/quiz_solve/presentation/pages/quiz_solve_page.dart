import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../../../shared/widgets/step_progress_bar.dart';
import '../../../chat/presentation/pages/chat_thread_page.dart';
import '../../domain/entities/quiz_attempt_result.dart';
import '../../domain/entities/quiz_to_solve.dart';
import '../bloc/quiz_solve_bloc.dart';
import '../bloc/quiz_solve_event.dart';
import '../bloc/quiz_solve_state.dart';

class QuizSolvePage extends StatelessWidget {
  const QuizSolvePage({
    super.key,
    required this.targetId,
    required this.targetDisplayName,
    this.onMatchCreated,
  });

  final String targetId;
  final String targetDisplayName;

  /// See `CandidateProfilePreviewPage.onMatchCreated` — threaded through
  /// from there and invoked when a solve on this page results in a new
  /// match, so Browse can refresh its already-matched exclusion.
  final VoidCallback? onMatchCreated;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<QuizSolveBloc>()..add(QuizSolveStarted(targetId: targetId, targetDisplayName: targetDisplayName)),
      child: _QuizSolveView(
        targetId: targetId,
        targetDisplayName: targetDisplayName,
        onMatchCreated: onMatchCreated,
      ),
    );
  }
}

class _QuizSolveView extends StatelessWidget {
  const _QuizSolveView({required this.targetId, required this.targetDisplayName, this.onMatchCreated});

  final String targetId;
  final String targetDisplayName;
  final VoidCallback? onMatchCreated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.quizSolvePageTitle(targetDisplayName))),
      body: SafeArea(
        child: BlocBuilder<QuizSolveBloc, QuizSolveState>(
          builder: (context, state) {
            if (state.isLoading) return const AppLoadingIndicator();

            if (state.loadFailure != null) {
              return _ErrorView(
                message: _messageFor(state.loadFailure!, l10n),
                onRetry: () => context
                    .read<QuizSolveBloc>()
                    .add(QuizSolveStarted(targetId: targetId, targetDisplayName: targetDisplayName)),
              );
            }

            if (state.result != null) {
              return _ResultView(result: state.result!, quiz: state.quiz, l10n: l10n, onMatchCreated: onMatchCreated);
            }

            if (state.actionFailure != null) {
              return _ErrorView(message: _messageFor(state.actionFailure!, l10n), onRetry: null);
            }

            final quiz = state.quiz;
            if (quiz == null) return const SizedBox.shrink();
            return _QuestionView(quiz: quiz, state: state);
          },
        ),
      ),
    );
  }
}

String _messageFor(Failure failure, AppLocalizations l10n) {
  final code = switch (failure) {
    BusinessRuleFailure(:final code) => code,
    NotFoundFailure(:final message) => message,
    _ => null,
  };
  return switch (code) {
    'attempt-pending' => l10n.quizSolveAttemptPendingMessage,
    'max-attempts-reached' => l10n.quizSolveMaxAttemptsMessage,
    'cooldown-active' => l10n.quizSolveCooldownMessage,
    'already-matched' => l10n.quizSolveAlreadyMatchedMessage,
    'target-has-no-active-quiz' || 'quiz-not-active' || 'quiz-has-no-questions' =>
      l10n.quizSolveQuizUnavailableMessage,
    _ => l10n.genericErrorTitle,
  };
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({required this.quiz, required this.state});

  final QuizToSolve quiz;
  final QuizSolveState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final bloc = context.read<QuizSolveBloc>();
    final question = quiz.questions[state.currentIndex];
    final order = state.optionOrder[state.currentIndex] ?? const [];
    final selected = state.selectedDisplayIndex[state.currentIndex];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StepProgressBar(current: state.currentIndex, total: quiz.questions.length),
          const SizedBox(height: 16),
          Text(
            l10n.quizSolveQuestionCounter(state.currentIndex + 1, quiz.questions.length),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: brand.muted),
          ),
          const SizedBox(height: 6),
          Text(question.questionText, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.separated(
              itemCount: order.length,
              separatorBuilder: (_, _) => const SizedBox(height: 9),
              itemBuilder: (context, displayIndex) {
                final isSelected = selected == displayIndex;
                return AppCard(
                  borderRadius: AppRadii.listRow,
                  onTap: () => bloc.add(QuizSolveOptionSelected(displayIndex)),
                  child: Row(
                    children: [
                      Expanded(child: Text(question.options[order[displayIndex]])),
                      if (isSelected) Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          AppPrimaryButton(
            label: state.isLastQuestion ? l10n.quizSolveSubmitAction : l10n.continueAction,
            isLoading: state.isSubmitting,
            onPressed: state.canProceed ? () => bloc.add(const QuizSolveNextRequested()) : null,
          ),
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({required this.result, required this.quiz, required this.l10n, this.onMatchCreated});

  final QuizAttemptResult result;
  final QuizToSolve? quiz;
  final AppLocalizations l10n;
  final VoidCallback? onMatchCreated;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final matched = result.passed && quiz != null;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              result.passed ? Icons.celebration : Icons.sentiment_dissatisfied,
              size: 48,
              color: result.passed ? Theme.of(context).colorScheme.primary : brand.muted,
            ),
            const SizedBox(height: 16),
            Text(
              result.passed ? l10n.quizSolvePassedTitle : l10n.quizSolveFailedTitle,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.quizSolveScoreSummary(result.score, result.questionCount, result.threshold),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: brand.muted),
            ),
            if (matched) ...[
              const SizedBox(height: 24),
              Text(quiz!.targetDisplayName, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: AppRadii.card,
                child: SizedBox(
                  width: double.infinity,
                  height: 220,
                  child: quiz!.targetMainPhotoUrl == null
                      ? ColoredBox(color: brand.elevatedSurface)
                      : Image.network(quiz!.targetMainPhotoUrl!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 24),
              AppPrimaryButton(
                label: l10n.quizSolveMessageAction(quiz!.targetDisplayName),
                onPressed: () {
                  onMatchCreated?.call();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  Navigator.of(context).push(
                    FadePageRoute(builder: (_) => ChatThreadPage(attemptId: result.attemptId)),
                  );
                },
              ),
              const SizedBox(height: 9),
              AppSecondaryButton(
                label: l10n.quizSolveKeepSolvingAction,
                onPressed: () {
                  onMatchCreated?.call();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ] else ...[
              const SizedBox(height: 24),
              AppPrimaryButton(label: l10n.quizSolveDoneAction, onPressed: () => Navigator.of(context).pop()),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            AppPrimaryButton(
              label: onRetry != null ? l10n.retryAction : l10n.quizSolveDoneAction,
              onPressed: onRetry ?? () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
