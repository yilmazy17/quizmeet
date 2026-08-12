import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/repositories/premium_repository.dart';
import 'premium_event.dart';
import 'premium_state.dart';

class PremiumBloc extends Bloc<PremiumEvent, PremiumState> {
  PremiumBloc(this._repository) : super(const PremiumState()) {
    on<PremiumStarted>(_onStarted);
    on<PremiumPurchaseRequested>(_onPurchaseRequested);
    on<PremiumRestoreRequested>(_onRestoreRequested);
    on<PremiumRetryCreditPurchaseRequested>(_onRetryCreditPurchaseRequested);
  }

  final PremiumRepository _repository;

  Future<void> _onStarted(PremiumStarted event, Emitter<PremiumState> emit) async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    final statusResult = await _repository.fetchStatus();
    if (statusResult case Err(:final failure)) {
      emit(state.copyWith(isLoading: false, failure: failure));
      return;
    }
    final status = (statusResult as Ok).value;
    final plansResult = await _repository.fetchSubscriptionPlans();
    final retryPlansResult = await _repository.fetchRetryCreditPlans();
    final quizCreditPlansResult = await _repository.fetchQuizCreditPlans();
    // Only needed to filter the subscribe paywall's plan list for an
    // already-premium solver reopening it to change plans — skip the extra
    // RevenueCat round-trip for everyone else.
    final activeProductIdResult = status.isPremium
        ? await _repository.fetchActiveSubscriptionProductId()
        : null;
    emit(state.copyWith(
      isLoading: false,
      status: status,
      activeSubscriptionProductId: activeProductIdResult?.when(
        ok: (id) => id,
        err: (_) => null,
      ),
      subscriptionPlans: plansResult.when(ok: (plans) => plans, err: (_) => const []),
      retryCreditPlans: retryPlansResult.when(ok: (plans) => plans, err: (_) => const []),
      quizCreditPlans: quizCreditPlansResult.when(ok: (plans) => plans, err: (_) => const []),
    ));
  }

  Future<void> _onPurchaseRequested(PremiumPurchaseRequested event, Emitter<PremiumState> emit) async {
    emit(state.copyWith(isPurchasing: true, clearActionFailure: true));
    final result = await _repository.purchase(event.plan);
    result.when(
      ok: (_) => emit(state.copyWith(isPurchasing: false, isComplete: true)),
      err: (failure) => emit(_afterPurchaseFailure(failure)),
    );
  }

  Future<void> _onRestoreRequested(PremiumRestoreRequested event, Emitter<PremiumState> emit) async {
    emit(state.copyWith(isPurchasing: true, clearActionFailure: true));
    final result = await _repository.restorePurchases();
    await result.when(
      ok: (_) async {
        final statusResult = await _repository.fetchStatus();
        statusResult.when(
          ok: (status) =>
              emit(state.copyWith(isPurchasing: false, status: status, isComplete: status.isPremium)),
          err: (failure) => emit(state.copyWith(isPurchasing: false, actionFailure: failure)),
        );
      },
      err: (failure) async => emit(state.copyWith(isPurchasing: false, actionFailure: failure)),
    );
  }

  Future<void> _onRetryCreditPurchaseRequested(
    PremiumRetryCreditPurchaseRequested event,
    Emitter<PremiumState> emit,
  ) async {
    emit(state.copyWith(isPurchasing: true, clearActionFailure: true));
    final purchaseResult = await _repository.purchase(event.plan);
    if (purchaseResult case Err(:final failure)) {
      emit(_afterPurchaseFailure(failure));
      return;
    }
    // Purchase succeeded — immediately spend the credit it just granted on
    // the target the user was actually trying to unlock.
    final useResult = await _repository.useRetryCredit(event.targetId);
    useResult.when(
      ok: (_) => emit(state.copyWith(isPurchasing: false, isComplete: true)),
      err: (failure) => emit(state.copyWith(isPurchasing: false, actionFailure: failure)),
    );
  }

  PremiumState _afterPurchaseFailure(Failure failure) {
    // A user-cancelled purchase isn't an error worth surfacing — just stop
    // the loading spinner and let them try again.
    if (failure is BusinessRuleFailure && failure.code == 'purchase-cancelled') {
      return state.copyWith(isPurchasing: false);
    }
    return state.copyWith(isPurchasing: false, actionFailure: failure);
  }
}
