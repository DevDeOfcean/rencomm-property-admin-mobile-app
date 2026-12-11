import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../blocs/billing/billing_bloc.dart';
import '../../blocs/billing/billing_event.dart';
import '../../blocs/billing/billing_state.dart';

class SubscriptionDetailsPage extends StatelessWidget {
  final Map<String, dynamic> planDetails;

  const SubscriptionDetailsPage({super.key, required this.planDetails});

  bool get _isChange => planDetails['mode'] == 'change';

  @override
  Widget build(BuildContext context) {
    final features = List<String>.from(planDetails['features'] ?? const []);
    final currency = planDetails['currency']?.toString() ?? 'QR';
    final amount = (planDetails['finalPrice'] as num?)?.toDouble() ?? 0;
    final period = planDetails['billingPeriod']?.toString() ?? 'Monthly';

    return BlocConsumer<BillingBloc, BillingState>(
      listener: (context, state) {
        if (state is BillingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        } else if (state is BillingActionSuccess) {
          if (_isChange) {
            Navigator.pop(context);
          } else {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/login',
              (route) => false,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Subscription confirmed. You can now sign in.'),
              ),
            );
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is BillingLoading;
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              'Plan Details',
              style: GoogleFonts.montserrat(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.black87),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(context).primaryColor.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.stars_outlined,
                            size: 58, color: Theme.of(context).primaryColor),
                        const SizedBox(height: 16),
                        Text(
                          planDetails['name']?.toString() ?? 'Subscription plan',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.montserrat(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$currency ${amount.toStringAsFixed(2)} / $period',
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        if ((planDetails['discountPercent'] as num? ?? 0) > 0)
                          Text(
                            '${planDetails['discountPercent']}% discount applied',
                            style: TextStyle(color: Colors.green[700]),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Features Included',
                    style: GoogleFonts.montserrat(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...features.map(
                    (feature) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 20, color: Colors.green[600]),
                          const SizedBox(width: 12),
                          Expanded(child: Text(feature)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (!_isChange)
                    const Text(
                      'This confirms your plan and activates your account. No payment is collected in the app at this stage.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            if (_isChange) {
                              context.read<BillingBloc>().add(
                                    ManageSubscription(
                                      action: 'change',
                                      planId: planDetails['id']?.toString(),
                                    ),
                                  );
                            } else {
                              context.read<BillingBloc>().add(
                                    ConfirmSignupSubscription(
                                      planDetails['id'].toString(),
                                    ),
                                  );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            _isChange ? 'Confirm Plan Change' : 'Confirm & Subscribe',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
