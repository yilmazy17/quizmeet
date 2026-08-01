import 'package:equatable/equatable.dart';

/// Free, non-premium users get this many quiz-solve attempts per rolling
/// 24h window (§6) — shown on the daily-limit paywall.
const kFreeDailySolveLimit = 5;

/// The current user's premium/limits snapshot, read from `users/{uid}`.
class PremiumStatus extends Equatable {
  const PremiumStatus({
    required this.isPremium,
    required this.extraRetryCredits,
    required this.extraQuizCredits,
    required this.dailySolveCount,
    required this.dailySolveResetAt,
  });

  final bool isPremium;

  /// Consumable "retry a locked pair" credits purchased one at a time —
  /// spendable on whichever match is currently cooldown/attempt-capped.
  final int extraRetryCredits;

  /// Consumable "one more quiz solve" credits, purchased in packs (1/5/10)
  /// — let a free-tier user keep solving past the daily cap without going
  /// premium. Spent automatically by `submitQuizAttempt` once the free
  /// count is exhausted.
  final int extraQuizCredits;

  final int dailySolveCount;

  /// When the current rolling 24h window's [dailySolveCount] resets to 0.
  /// Null until the first solve of a fresh window.
  final DateTime? dailySolveResetAt;

  /// Whether the free daily solve cap is currently blocking this user —
  /// false for premium users regardless of count. Doesn't account for
  /// [extraQuizCredits] — see [isBlockedFromSolving] for the check that
  /// actually gates the "solve quiz" action.
  bool get dailyLimitReached {
    if (isPremium) return false;
    final resetAt = dailySolveResetAt;
    if (resetAt == null || !DateTime.now().isBefore(resetAt)) return false;
    return dailySolveCount >= kFreeDailySolveLimit;
  }

  /// The actual gate for the "solve quiz" action: blocked only when the
  /// free daily cap is hit *and* there's no purchased quiz credit to fall
  /// back on (premium users are never blocked, per [dailyLimitReached]).
  bool get isBlockedFromSolving => dailyLimitReached && extraQuizCredits <= 0;

  /// Time left until the daily count resets, or null if not currently
  /// mid-window (i.e. [dailyLimitReached] would be false).
  Duration? get timeUntilDailyReset {
    final resetAt = dailySolveResetAt;
    if (resetAt == null) return null;
    final remaining = resetAt.difference(DateTime.now());
    return remaining.isNegative ? null : remaining;
  }

  @override
  List<Object?> get props =>
      [isPremium, extraRetryCredits, extraQuizCredits, dailySolveCount, dailySolveResetAt];
}
