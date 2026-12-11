import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/models/subscription_plan_model.dart';
import '../../../core/routes/app_routes.dart';
import '../../blocs/billing/billing_bloc.dart';
import '../../blocs/billing/billing_event.dart';
import '../../blocs/billing/billing_state.dart';

class SubscriptionPlanPage extends StatefulWidget {
  final bool isChange;

  const SubscriptionPlanPage({super.key, this.isChange = false});

  @override
  State<SubscriptionPlanPage> createState() => _SubscriptionPlanPageState();
}

class _SubscriptionPlanPageState extends State<SubscriptionPlanPage> {
  SubscriptionPlanModel? _selectedPlan;
  bool _requestedPlans = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_requestedPlans) {
      _requestedPlans = true;
      context.read<BillingBloc>().add(LoadAvailablePlans());
    }
  }

  void _handleProceed() {
    final plan = _selectedPlan;
    if (plan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a plan to proceed')),
      );
      return;
    }
    Navigator.pushNamed(
      context,
      AppRoutes.subscriptionDetails,
      arguments: {...plan.toJson(), 'mode': widget.isChange ? 'change' : 'signup'},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.isChange ? 'Change Subscription' : 'Select Subscription',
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
        child: BlocBuilder<BillingBloc, BillingState>(
          builder: (context, state) {
            if (state is BillingLoading || state is BillingInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is BillingError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Unable to load plans: ${state.message}'),
                ),
              );
            }
            final plans =
                state is BillingPlansLoaded ? state.plans : <SubscriptionPlanModel>[];
            if (plans.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('There are no active subscription plans right now.'),
                ),
              );
            }

            return Column(
              children: [
                if (!widget.isChange)
                  TextButton.icon(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.registration,
                      arguments: {'editPending': true},
                    ),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit registration details'),
                  ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: plans.length,
                    itemBuilder: (context, index) {
                      final plan = plans[index];
                      final selected = _selectedPlan?.id == plan.id;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedPlan = plan),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: selected ? Colors.blue[50] : Colors.white,
                            border: Border.all(
                              color: selected
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey[300]!,
                              width: selected ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      plan.name,
                                      style: GoogleFonts.montserrat(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                  if (plan.isPopular)
                                    const Chip(label: Text('Popular')),
                                  if (selected)
                                    Icon(Icons.check_circle,
                                        color: Theme.of(context).primaryColor),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  if (plan.discountPercent > 0) ...[
                                    Text(
                                      '${plan.currency} ${plan.price.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        decoration: TextDecoration.lineThrough,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Text(
                                    '${plan.currency} ${plan.finalPrice.toStringAsFixed(2)} / ${plan.billingPeriod}',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                              if (plan.discountPercent > 0)
                                Text('${plan.discountPercent}% plan discount'),
                              const SizedBox(height: 12),
                              Text(
                                'Properties: ${plan.properties == 0 ? 'Unlimited' : plan.properties}  ·  Staff: ${plan.staff == 0 ? 'Unlimited' : plan.staff}',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              const SizedBox(height: 12),
                              ...plan.features.map(
                                (feature) => Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: Row(
                                    children: [
                                      Icon(Icons.check,
                                          size: 16, color: Colors.green[600]),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(feature)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: Colors.white,
                  child: ElevatedButton(
                    onPressed: _handleProceed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      widget.isChange ? 'Review Plan Change' : 'Proceed',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
