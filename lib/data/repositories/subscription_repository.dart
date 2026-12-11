import 'package:dio/dio.dart';
import '../../core/models/app_subscription_model.dart';
import '../../core/models/subscription_plan_model.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/storage_helper.dart';
import '../../utils/debug_utils.dart';

class SubscriptionRepository {
  final ApiClient _apiClient;

  SubscriptionRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  Future<AppSubscriptionModel?> getMySubscription() async {
    try {
      final response = await _apiClient.dio.get('/subscriptions/my');
      if (response.statusCode == 200 && response.data != null) {
        final subscription = response.data['subscription'];
        if (subscription != null) {
          return AppSubscriptionModel.fromJson(
            Map<String, dynamic>.from(subscription),
          );
        }
      }
      return null;
    } catch (error) {
      consoleLog('Error in getMySubscription: $error');
      rethrow;
    }
  }

  Future<List<SubscriptionPaymentModel>> getMyPayments() async {
    try {
      final response = await _apiClient.dio.get('/subscriptions/my/payments');
      final data = List<dynamic>.from(response.data['payments'] ?? const []);
      return data
          .map((json) => SubscriptionPaymentModel.fromJson(
                Map<String, dynamic>.from(json),
              ))
          .toList();
    } catch (error) {
      consoleLog('Error in getMyPayments: $error');
      rethrow;
    }
  }

  Future<List<SubscriptionPlanModel>> getAvailablePlans() async {
    final response = await _apiClient.dio.get('/subscriptions/plans');
    final plans = List<dynamic>.from(response.data['plans'] ?? const []);
    return plans
        .map((plan) => SubscriptionPlanModel.fromJson(
              Map<String, dynamic>.from(plan),
            ))
        .toList();
  }

  Future<void> confirmSignup(String planId) async {
    final setupToken = await StorageHelper.getPendingSetupToken();
    if (setupToken == null || setupToken.isEmpty) {
      throw StateError('Registration session expired. Sign in again.');
    }
    await _apiClient.dio.post(
      '/subscriptions/signup/confirm',
      data: {'planId': planId},
      options: Options(headers: {'Authorization': 'Bearer $setupToken'}),
    );
    await StorageHelper.clearPendingRegistration();
  }

  Future<void> manageSubscription({
    required String action,
    String? planId,
  }) async {
    await _apiClient.dio.post(
      '/subscriptions/my/manage',
      data: {
        'action': action,
        if (planId != null) 'planId': planId,
      },
    );
  }
}
