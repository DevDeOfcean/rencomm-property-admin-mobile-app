import 'package:equatable/equatable.dart';

abstract class BillingEvent extends Equatable {
  const BillingEvent();

  @override
  List<Object?> get props => [];
}

class LoadBillingInfo extends BillingEvent {}

class LoadAvailablePlans extends BillingEvent {}

class ConfirmSignupSubscription extends BillingEvent {
  final String planId;

  const ConfirmSignupSubscription(this.planId);

  @override
  List<Object?> get props => [planId];
}

class ManageSubscription extends BillingEvent {
  final String action;
  final String? planId;

  const ManageSubscription({required this.action, this.planId});

  @override
  List<Object?> get props => [action, planId];
}
