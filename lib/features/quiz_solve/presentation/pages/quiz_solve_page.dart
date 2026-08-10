import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../core/utils/result.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/domain/moderation_types.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../../../shared/widgets/report_modal.dart';
import '../../../../shared/widgets/step_progress_bar.dart';
import '../../../chat/presentation/pages/chat_thread_page.dart';
import '../../../premium/domain/repositories/premium_repository.dart';
import '../../../premium/presentation/pages/retry_paywall_page.dart';
import '../../../premium/presentation/widgets/paywall_sheet.dart';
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
      create: (_) => sl<QuizSolveBloc>()
        ..add(
          QuizSolveStarted(
            targetId: targetId,
            targetDisplayName: targetDisplayName,
          ),
        ),
      child: _QuizSolveView(
        targetId: targetId,
        targetDisplayName: targetDisplayName,
        onMatchCreated: onMatchCreated,
      ),
    );
  }
}

class _QuizSolveView extends StatefulWidget {
  const _QuizSolveView({
    required this.targetId,
    required this.targetDisplayName,
    this.onMatchCreated,
  });

  final String targetId;
  final String targetDisplayName;
  final VoidCallback? onMatchCreated;

  @override
  State<_QuizSolveView> createState() => _QuizSolveViewState();
}

class _QuizSolveViewState extends State<_QuizSolveView> {
  bool _allowPop = false;
  bool _isHandlingPop = false;

  Future<void> _confirmAbandon() async {
    if (_isHandlingPop) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.quizSolveExitConfirmTitle),
        content: Text(l10n.quizSolveExitConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.quizSolveExitConfirmAction,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isHandlingPop = true);
    final completion = Completer<bool>();
    context.read<QuizSolveBloc>().add(
      QuizSolveAbandonRequested(completion: completion),
    );
    final succeeded = await completion.future;
    if (!mounted) return;
    if (succeeded) {
      setState(() => _allowPop = true);
      Navigator.of(context).pop();
      return;
    }
    setState(() => _isHandlingPop = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.genericErrorTitle)));
  }

  Future<void> _reportTarget() async {
    final l10n = AppLocalizations.of(context);
    final submitted = await ReportModal.show(
      context,
      targetUserId: widget.targetId,
      sourceScreen: ReportSource.discover,
      reportTypes: ReportType.values,
    );
    if (submitted != true || !mounted) return;

    final bloc = context.read<QuizSolveBloc>();
    final state = bloc.state;
    final stillSolving =
        !state.isLoading &&
        state.quiz != null &&
        state.result == null &&
        !state.isSubmitting;

    if (!stillSolving) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.reportSuccessMessage)));
      return;
    }

    // Reporting mid-solve ends the attempt right here rather than letting
    // it continue — the same zero-score submission `_confirmAbandon` uses
    // for a manual exit, so it counts as a genuine failed attempt
    // (cooldown/cap included) instead of just closing the page for free.
    final completion = Completer<bool>();
    bloc.add(QuizSolveAbandonRequested(completion: completion));
    await completion.future;
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _allowPop = true);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.quizSolveReportStoppedMessage)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<QuizSolveBloc, QuizSolveState>(
      builder: (context, state) {
        final hasActiveQuiz =
            !state.isLoading &&
            state.quiz != null &&
            state.result == null &&
            state.actionFailure == null;
        return PopScope(
          canPop: _allowPop || !hasActiveQuiz,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && hasActiveQuiz && !state.isSubmitting) {
              _confirmAbandon();
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.quizSolvePageTitle(widget.targetDisplayName)),
              actions: [
                IconButton(
                  onPressed: _reportTarget,
                  icon: const Icon(Icons.flag_outlined),
                  tooltip: l10n.reportProfileAction,
                ),
              ],
            ),
            body: SafeArea(
              child: Builder(
                builder: (context) {
                  if (state.isLoading) return const AppLoadingIndicator();

                  if (state.loadFailure != null) {
                    return _ErrorView(
                      message: _messageFor(state.loadFailure!, l10n),
                      onRetry: () => context.read<QuizSolveBloc>().add(
                        QuizSolveStarted(
                          targetId: widget.targetId,
                          targetDisplayName: widget.targetDisplayName,
                        ),
                      ),
                    );
                  }

                  if (state.result != null) {
                    return _ResultView(
                      result: state.result!,
                      quiz: state.quiz,
                      targetId: widget.targetId,
                      targetDisplayName: widget.targetDisplayName,
                      l10n: l10n,
                      onMatchCreated: widget.onMatchCreated,
                      retryUsed: state.retryUsed,
                      enforceAttemptLimits: state.enforceAttemptLimits,
                    );
                  }

                  if (state.actionFailure != null) {
                    return _ErrorView(
                      message: _messageFor(state.actionFailure!, l10n),
                      onRetry: null,
                    );
                  }

                  final quiz = state.quiz;
                  if (quiz == null) return const SizedBox.shrink();
                  return _QuestionView(quiz: quiz, state: state);
                },
              ),
            ),
          ),
        );
      },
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
    'target-has-no-active-quiz' ||
    'quiz-not-active' ||
    'quiz-has-no-questions' => l10n.quizSolveQuizUnavailableMessage,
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
          StepProgressBar(
            current: state.currentIndex,
            total: quiz.questions.length,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.quizSolveQuestionCounter(
              state.currentIndex + 1,
              quiz.questions.length,
            ),
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: brand.muted),
          ),
          const SizedBox(height: 6),
          Text(
            question.questionText,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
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
                      Expanded(
                        child: Text(question.options[order[displayIndex]]),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          AppPrimaryButton(
            label: state.isLastQuestion
                ? l10n.quizSolveSubmitAction
                : l10n.continueAction,
            isLoading: state.isSubmitting,
            onPressed: state.canProceed
                ? () => bloc.add(const QuizSolveNextRequested())
                : null,
          ),
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.result,
    required this.quiz,
    required this.targetId,
    required this.targetDisplayName,
    required this.l10n,
    this.onMatchCreated,
    required this.retryUsed,
    required this.enforceAttemptLimits,
  });

  final QuizAttemptResult result;
  final QuizToSolve? quiz;
  final String targetId;
  final String targetDisplayName;
  final AppLocalizations l10n;
  final VoidCallback? onMatchCreated;

  /// See `QuizSolveState.retryUsed`/`.enforceAttemptLimits` — once both are
  /// true, a paid retry has already been spent this session, so the failed
  /// branch below stops offering another one.
  final bool retryUsed;
  final bool enforceAttemptLimits;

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
            result.passed || quiz?.targetMainPhotoUrl == null
                ? Icon(
                    result.passed
                        ? Icons.celebration
                        : Icons.sentiment_dissatisfied,
                    size: 48,
                    color: result.passed
                        ? Theme.of(context).colorScheme.primary
                        : brand.muted,
                  )
                : ClipRRect(
                    borderRadius: AppRadii.card,
                    child: SizedBox(
                      width: 160,
                      height: 160,
                      child: Image.network(
                        quiz!.targetMainPhotoUrl!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
            const SizedBox(height: 16),
            Text(
              result.passed
                  ? l10n.quizSolvePassedTitle
                  : l10n.quizSolveFailedMessage(
                      targetDisplayName,
                      result.threshold - result.score,
                    ),
              style: result.passed
                  ? Theme.of(context).textTheme.headlineSmall
                  : Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.quizSolveScoreSummary(
                result.score,
                result.questionCount,
                result.threshold,
              ),
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: brand.muted),
            ),
            if (matched) ...[
              const SizedBox(height: 24),
              Text(
                quiz!.targetDisplayName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: AppRadii.card,
                child: SizedBox(
                  width: double.infinity,
                  height: 220,
                  child: quiz!.targetMainPhotoUrl == null
                      ? ColoredBox(color: brand.elevatedSurface)
                      : Image.network(
                          quiz!.targetMainPhotoUrl!,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const SizedBox(height: 24),
              AppPrimaryButton(
                label: l10n.quizSolveMessageAction(quiz!.targetDisplayName),
                onPressed: () {
                  onMatchCreated?.call();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  Navigator.of(context).push(
                    FadePageRoute(
                      builder: (_) =>
                          ChatThreadPage(attemptId: result.attemptId),
                    ),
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
            ] else if (!result.passed && retryUsed && enforceAttemptLimits) ...[
              const SizedBox(height: 24),
              AppPrimaryButton(
                label: l10n.quizSolveDoneAction,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ] else if (!result.passed) ...[
              const SizedBox(height: 24),
              _FailedResultActions(
                targetId: targetId,
                targetDisplayName: targetDisplayName,
                targetMainPhotoUrl: quiz?.targetMainPhotoUrl,
                score: result.score,
                questionCount: result.questionCount,
                threshold: result.threshold,
                l10n: l10n,
              ),
            ] else ...[
              const SizedBox(height: 24),
              AppPrimaryButton(
                label: l10n.quizSolveDoneAction,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The failed-result "Retry"/"Done" actions. Every failed attempt
/// immediately sets a ~45-day cooldown server-side (see
/// `submitQuizAttempt`), so this shows on every failure, not just once a
/// pair happens to be locked.
///
/// "Retry" first checks whether the solver can already retry for free —
/// premium (which bypasses the cooldown check entirely, server-side) or an
/// already-owned `extraRetryCredits` (spent via `useRetryCredit`, which
/// also voids the failed attempt so the resubmit isn't blocked). Only if
/// neither applies does it fall through to the retry paywall (screen 3).
/// Either path succeeding re-solves the same quiz in place by re-adding
/// `QuizSolveStarted` to this page's existing bloc, rather than pushing a
/// new page.
class _FailedResultActions extends StatefulWidget {
  const _FailedResultActions({
    required this.targetId,
    required this.targetDisplayName,
    this.targetMainPhotoUrl,
    required this.score,
    required this.questionCount,
    required this.threshold,
    required this.l10n,
  });

  final String targetId;
  final String targetDisplayName;
  final String? targetMainPhotoUrl;
  final int score;
  final int questionCount;
  final int threshold;
  final AppLocalizations l10n;

  @override
  State<_FailedResultActions> createState() => _FailedResultActionsState();
}

class _FailedResultActionsState extends State<_FailedResultActions> {
  bool _isProcessing = false;

  Future<void> _handleRetry() async {
    final bloc = context.read<QuizSolveBloc>();
    setState(() => _isProcessing = true);

    final statusResult = await sl<PremiumRepository>().fetchStatus();
    if (!context.mounted) return;
    final status = statusResult.when(ok: (s) => s, err: (_) => null);

    var canRetryNow = status?.isPremium == true;
    if (!canRetryNow && (status?.extraRetryCredits ?? 0) > 0) {
      final useResult = await sl<PremiumRepository>().useRetryCredit(
        widget.targetId,
      );
      if (!context.mounted) return;
      if (useResult case Err()) {
        setState(() => _isProcessing = false);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(widget.l10n.genericErrorTitle)),
          );
        return;
      }
      canRetryNow = true;
    }

    if (!canRetryNow) {
      setState(() => _isProcessing = false);
      if (!context.mounted) return;
      final unlocked = await showPaywallSheet<bool>(
        context,
        (_) => RetryPaywallPage(
          targetId: widget.targetId,
          targetDisplayName: widget.targetDisplayName,
          targetMainPhotoUrl: widget.targetMainPhotoUrl,
          score: widget.score,
          questionCount: widget.questionCount,
          threshold: widget.threshold,
        ),
      );
      if (unlocked != true || !context.mounted) return;
      canRetryNow = true;
      setState(() => _isProcessing = true);
    }

    bloc.add(
      QuizSolveStarted(
        targetId: widget.targetId,
        targetDisplayName: widget.targetDisplayName,
        isRetry: true,
      ),
    );
    if (mounted) setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppPrimaryButton(
          label: widget.l10n.quizSolveRetryAction,
          isLoading: _isProcessing,
          onPressed: _handleRetry,
        ),
        const SizedBox(height: 9),
        AppSecondaryButton(
          label: widget.l10n.quizSolveDoneAction,
          onPressed: _isProcessing ? null : () => Navigator.of(context).pop(),
        ),
      ],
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
              label: onRetry != null
                  ? l10n.retryAction
                  : l10n.quizSolveDoneAction,
              onPressed: onRetry ?? () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
