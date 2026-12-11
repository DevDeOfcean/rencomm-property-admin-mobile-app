import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../blocs/billing/billing_bloc.dart';
import '../../blocs/billing/billing_state.dart';
import '../../../core/models/app_subscription_model.dart';
import '../../blocs/billing/billing_event.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/routes/app_route_observer.dart';

class BillingPage extends StatefulWidget {
  const BillingPage({super.key});

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> with RouteAware {
  PageRoute<dynamic>? _subscribedRoute;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _subscribedRoute) {
      if (_subscribedRoute != null) {
        appRouteObserver.unsubscribe(this);
      }
      _subscribedRoute = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPush() => _loadBillingInfo();

  @override
  void didPopNext() => _loadBillingInfo();

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  void _loadBillingInfo() {
    if (mounted) {
      context.read<BillingBloc>().add(LoadBillingInfo());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('My Subscription',
            style: GoogleFonts.montserrat(
                color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SafeArea(
        child: BlocConsumer<BillingBloc, BillingState>(
          listener: (context, state) {
            if (state is BillingError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(state.message), backgroundColor: Colors.red),
              );
            } else if (state is BillingActionSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            if (state is BillingLoading ||
                state is BillingInitial ||
                state is BillingActionSuccess) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is BillingLoaded) {
              final sub = state.subscription;
              final payments = state.payments;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCurrentPlanCard(context, sub),
                    const SizedBox(height: 24),
                    _buildActionsList(context, sub),
                    const SizedBox(height: 24),
                    Text(
                      'Payment History',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildPaymentHistoryList(payments),
                  ],
                ),
              );
            } else if (state is BillingError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  const Text('Refreshing subscription details...'),
                  TextButton(
                    onPressed: _loadBillingInfo,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCurrentPlanCard(
      BuildContext context, AppSubscriptionModel? sub) {
    if (sub == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'No subscription is linked to this account yet.',
          textAlign: TextAlign.center,
        ),
      );
    }

    final dateFormat = DateFormat('MMM dd, yyyy');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current Plan',
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: sub.status == 'Active'
                      ? Colors.green.withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  sub.status,
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: sub.status == 'Active'
                        ? Colors.green[700]
                        : Colors.orange[700],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            sub.planName,
            style: GoogleFonts.montserrat(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'QR ${sub.amount.toStringAsFixed(2)} / ${sub.billingPeriod}',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Divider(height: 32),
          _buildInfoRow('Started', dateFormat.format(sub.startDate)),
          const SizedBox(height: 12),
          _buildInfoRow('Due date', dateFormat.format(sub.endDate)),
          const SizedBox(height: 12),
          _buildInfoRow('Billing period', sub.billingPeriod),
          const SizedBox(height: 12),
          _buildInfoRow(
            'Property limit',
            sub.propertyLimit == 0 ? 'Unlimited' : '${sub.propertyLimit}',
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            'Staff limit',
            sub.staffLimit == 0 ? 'Unlimited' : '${sub.staffLimit}',
          ),
          if (sub.discountAmount > 0) ...[
            const SizedBox(height: 12),
            _buildInfoRow(
              'Discount',
              'QR ${sub.discountAmount.toStringAsFixed(2)}',
            ),
          ],
          if (sub.features.isNotEmpty) ...[
            const Divider(height: 32),
            Text(
              'Included features',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            ...sub.features.map(
              (feature) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(Icons.check, size: 16, color: Colors.green[600]),
                    const SizedBox(width: 8),
                    Expanded(child: Text(feature)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildActionsList(
    BuildContext context,
    AppSubscriptionModel? subscription,
  ) {
    final isActive = subscription?.status == 'Active';
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            context,
            icon: Icons.autorenew,
            label: 'Renew',
            color: Theme.of(context).primaryColor,
            onTap: subscription == null ? null : () => _confirmRenew(context),
            disabled: subscription == null,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildActionButton(
            context,
            icon: Icons.arrow_upward,
            label: 'Upgrade',
            color: Colors.blue[600]!,
            onTap: subscription == null || !isActive
                ? null
                : () => Navigator.pushNamed(
                      context,
                      AppRoutes.subscriptionPlan,
                      arguments: {'mode': 'change'},
                    ),
            disabled: subscription == null || !isActive,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildActionButton(
            context,
            icon: Icons.arrow_downward,
            label: 'Downgrade',
            color: Colors.orange[600]!,
            onTap: subscription == null || !isActive
                ? null
                : () => Navigator.pushNamed(
                      context,
                      AppRoutes.subscriptionPlan,
                      arguments: {'mode': 'change'},
                    ),
            disabled: subscription == null || !isActive,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildActionButton(
            context,
            icon: Icons.cancel_outlined,
            label: 'Stop',
            color: Colors.red[600]!,
            onTap: subscription == null || !isActive
                ? null
                : () => _confirmStop(context),
            disabled: subscription == null || !isActive,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context,
      {required IconData icon,
      required String label,
      required Color color,
      required VoidCallback? onTap,
      bool disabled = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Opacity(
          opacity: disabled ? 0.45 : 1,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEBEBEB)),
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: GoogleFonts.montserrat(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          )),
    );
  }

  Future<void> _confirmStop(BuildContext context) async {
    final shouldStop = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Stop subscription?'),
        content: const Text(
          'Your plan will be marked as cancelled. You can renew later from this screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep plan'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Stop subscription'),
          ),
        ],
      ),
    );
    if (shouldStop == true && context.mounted) {
      context.read<BillingBloc>().add(
            const ManageSubscription(action: 'stop'),
          );
    }
  }

  Future<void> _confirmRenew(BuildContext context) async {
    final shouldRenew = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Renew subscription?'),
        content: const Text(
          'This extends or restarts your subscription dates. No payment is collected in the app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Renew'),
          ),
        ],
      ),
    );
    if (shouldRenew == true && context.mounted) {
      context.read<BillingBloc>().add(
            const ManageSubscription(action: 'renew'),
          );
    }
  }

  Widget _buildPaymentHistoryList(List<SubscriptionPaymentModel> payments) {
    if (payments.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16.0),
        child: Text('No payment history available.'),
      );
    }

    final dateFormat = DateFormat('MMM dd, yyyy');

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: payments.length,
      itemBuilder: (context, index) {
        final payment = payments[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      shape: BoxShape.circle,
                    ),
                    child:
                        const Icon(Icons.receipt_long, color: Colors.black54),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Subscription Payment',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateFormat.format(payment.paymentDate),
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'QR ${payment.amount}',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    payment.status,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: payment.status == 'Paid'
                          ? Colors.green[600]
                          : Colors.orange[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
