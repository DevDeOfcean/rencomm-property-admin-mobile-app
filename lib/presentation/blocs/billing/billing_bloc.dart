import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/subscription_repository.dart';
import 'billing_event.dart';
import 'billing_state.dart';

class BillingBloc extends Bloc<BillingEvent, BillingState> {
  final SubscriptionRepository _repository;

  BillingBloc({required SubscriptionRepository repository})
      : _repository = repository,
        super(BillingInitial()) {
    on<LoadBillingInfo>(_onLoadBillingInfo);
    on<LoadAvailablePlans>(_onLoadAvailablePlans);
    on<ConfirmSignupSubscription>(_onConfirmSignupSubscription);
    on<ManageSubscription>(_onManageSubscription);
  }

  Future<void> _onLoadBillingInfo(
    LoadBillingInfo event,
    Emitter<BillingState> emit,
  ) async {
    emit(BillingLoading());
    try {
      final subscription = await _repository.getMySubscription();
      final payments = await _repository.getMyPayments();
      emit(BillingLoaded(subscription: subscription, payments: payments));
    } catch (error) {
      emit(BillingError(error.toString()));
    }
  }

  Future<void> _onLoadAvailablePlans(
    LoadAvailablePlans event,
    Emitter<BillingState> emit,
  ) async {
    emit(BillingLoading());
    try {
      emit(BillingPlansLoaded(await _repository.getAvailablePlans()));
    } catch (error) {
      emit(BillingError(error.toString()));
    }
  }

  Future<void> _onConfirmSignupSubscription(
    ConfirmSignupSubscription event,
    Emitter<BillingState> emit,
  ) async {
    emit(BillingLoading());
    try {
      await _repository.confirmSignup(event.planId);
      emit(const BillingActionSuccess(
        'Subscription confirmed. You can now sign in.',
      ));
    } catch (error) {
      emit(BillingError(error.toString()));
    }
  }

  Future<void> _onManageSubscription(
    ManageSubscription event,
    Emitter<BillingState> emit,
  ) async {
    emit(BillingLoading());
    try {
      await _repository.manageSubscription(
        action: event.action,
        planId: event.planId,
      );
      emit(const BillingActionSuccess('Subscription updated.'));
      add(LoadBillingInfo());
    } catch (error) {
      emit(BillingError(error.toString()));
    }
  }
}
