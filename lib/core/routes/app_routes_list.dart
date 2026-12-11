import 'package:admin_mobile_app/presentation/pages/properties/add_property_page.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/user_model.dart';
import '../../core/utils/permission_helper.dart';
import '../../core/models/role_model.dart';
import '../../presentation/pages/settings/role_details_page.dart';
import '../../presentation/pages/settings/roles_page.dart';
import '../../presentation/pages/settings/settings_page.dart';
import 'package:flutter/material.dart';
import '../../presentation/pages/splash/splash_page.dart';
import '../../presentation/pages/login/login_page.dart';
import '../../presentation/pages/main_page.dart';
import '../../presentation/pages/people/add_person_page.dart';
import '../../presentation/pages/notifications/notifications_page.dart';
import '../../presentation/pages/people/person_details_page.dart';
import '../../presentation/pages/people/tenant_documents_page.dart';
import '../../presentation/pages/people/tenant_payment_history_page.dart';
import '../../presentation/pages/properties/property_details_page.dart';
import '../../presentation/pages/properties/properties_page.dart';
import 'package:admin_mobile_app/presentation/pages/people/staff_page.dart';
import '../../presentation/pages/registration/registration_page.dart';
import '../../presentation/pages/subscription/subscription_plan_page.dart';
import '../../presentation/pages/subscription/subscription_details_page.dart';
import '../../presentation/pages/billing/billing_page.dart';
import '../../presentation/pages/enquiries/enquiries_page.dart';
import '../../presentation/pages/leases/create_lease_page.dart';
import '../../presentation/pages/amenities/amenities_page.dart';
import '../../presentation/pages/repairs/repair_requests_page.dart';
import '../../presentation/pages/departments/departments_page.dart';
import '../../presentation/pages/leases/renewal_requests_page.dart';
import '../../presentation/pages/expenses/expenses_page.dart';
import 'app_routes.dart';

/// App routes configuration
///
/// This file contains the route map for the MaterialApp.
/// All route definitions should be centralized here.
class AppRoutesList {
  // Private constructor to prevent instantiation
  AppRoutesList._();

  /// The route map for MaterialApp
  static Map<String, WidgetBuilder> get routes => {
        AppRoutes.splash: (context) => const SplashPage(),
        AppRoutes.login: (context) => const LoginPage(),
        AppRoutes.dashboard: (context) => const MainPage(),
        AppRoutes.enquiries: (context) => _guard(
              context,
              'view_enquiries',
              const EnquiriesPage(),
            ),
        AppRoutes.createLease: (context) => _guard(
              context,
              'add_tenants',
              const CreateLeasePage(),
            ),
        AppRoutes.amenities: (context) => _guard(
              context,
              'view_amenities',
              const AmenitiesPage(),
            ),
        AppRoutes.repairs: (context) => _guard(
              context,
              'view_repairs',
              const RepairRequestsPage(),
            ),
        AppRoutes.services: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final ticket = args is Map ? args['ticket']?.toString() : null;
          return _guard(
            context,
            'view_repairs',
            RepairRequestsPage(initialTicket: ticket),
          );
        },
        AppRoutes.departments: (context) => _guard(
              context,
              'view_departments',
              const DepartmentsPage(),
            ),
        AppRoutes.renewals: (context) => _guard(
              context,
              'view_tenants',
              const RenewalRequestsPage(),
            ),
        AppRoutes.expenses: (context) => _guard(
              context,
              'view_expenses',
              const ExpensesPage(),
            ),
        AppRoutes.properties: (context) => _guard(
              context,
              'view_properties',
              const PropertiesPage(),
            ),
        AppRoutes.addProperty: (context) => _guard(
              context,
              'add_properties',
              const AddPropertyPage(),
            ),
        AppRoutes.addPerson: (context) {
          final args = ModalRoute.of(context)?.settings.arguments
              as Map<String, dynamic>?;
          final person = args?['person'];
          final isStaff =
              args?['initialRole'] == AppConstants.staff || person is UserModel;
          final page = AddPersonPage(
            person: person,
            initialRole: args?['initialRole'],
          );
          if (isStaff) {
            return _guardAll(
              context,
              [
                person == null ? 'add_staffs' : 'edit_staffs',
                'view_roles',
                'view_departments',
              ],
              page,
            );
          }
          return _guard(
            context,
            person == null ? 'add_tenants' : 'edit_tenants',
            page,
          );
        },
        AppRoutes.notifications: (context) => const NotificationsPage(),
        AppRoutes.personDetails: (context) {
          final person = ModalRoute.of(context)?.settings.arguments;
          return _guard(
            context,
            person is UserModel ? 'view_staffs' : 'view_tenants',
            const PersonDetailsPage(),
          );
        },
        AppRoutes.tenantDocuments: (context) => _guard(
              context,
              'view_tenants',
              const TenantDocumentsPage(),
            ),
        AppRoutes.propertyDetails: (context) => _guard(
              context,
              'view_properties',
              const PropertyDetailsPage(),
            ),
        AppRoutes.roles: (context) => _guard(
              context,
              'view_roles',
              const RolesPage(),
            ),
        AppRoutes.roleDetails: (context) => _guard(
              context,
              'view_roles',
              RoleDetailsPage(
                role: ModalRoute.of(context)!.settings.arguments as RoleModel,
              ),
            ),
        AppRoutes.tenantPaymentHistory: (context) {
          final args = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>;
          return _guard(
            context,
            'view_payments',
            TenantPaymentHistoryPage(
              tenantId: args['tenantId'],
              tenantName: args['tenantName'],
              leaseId: args['leaseId'],
            ),
          );
        },
        AppRoutes.staff: (context) => _guard(
              context,
              'view_staffs',
              const StaffPage(),
            ),
        AppRoutes.registration: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final isEditingPending =
              args is Map && args['editPending'] == true;
          return RegistrationPage(isEditingPending: isEditingPending);
        },
        AppRoutes.subscriptionPlan: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final isChange = args is Map && args['mode'] == 'change';
          return SubscriptionPlanPage(isChange: isChange);
        },
        AppRoutes.subscriptionDetails: (context) {
          final args = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>;
          return SubscriptionDetailsPage(planDetails: args);
        },
        AppRoutes.billing: (context) => _adminOnly(
              context,
              const BillingPage(),
            ),
        AppRoutes.settings: (context) => _guard(
              context,
              'change_password',
              const SettingsPage(),
            ),
      };

  static Widget _guard(
    BuildContext context,
    String permission,
    Widget page,
  ) {
    return PermissionHelper.hasPermission(context, permission)
        ? page
        : const _PermissionDeniedPage();
  }

  static Widget _guardAll(
    BuildContext context,
    List<String> permissions,
    Widget page,
  ) {
    return PermissionHelper.hasAllPermissions(context, permissions)
        ? page
        : const _PermissionDeniedPage();
  }

  static Widget _adminOnly(BuildContext context, Widget page) {
    return PermissionHelper.isAdmin(context)
        ? page
        : const _PermissionDeniedPage();
  }

  /// Get the initial route
  static String get initialRoute => AppRoutes.splash;
}

class _PermissionDeniedPage extends StatelessWidget {
  const _PermissionDeniedPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Access Restricted')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Your role does not have permission to access this screen.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
