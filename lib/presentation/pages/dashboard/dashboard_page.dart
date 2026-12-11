import 'package:admin_mobile_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/analytics/analytics_bloc.dart';
import '../../blocs/property/property_bloc.dart';
import 'widgets/dashboard_charts.dart';
import '../../../core/utils/excel_export_service.dart';
import 'package:intl/intl.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/models/analytics_model.dart';
import '../../widgets/ad_banner_carousel.dart';
import '../../../core/models/property_analytics_model.dart';
import 'widgets/dashboard_notification_action.dart';
import '../../../core/utils/permission_helper.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Future<void> _openServices(BuildContext context) async {
    await Navigator.pushNamed(context, AppRoutes.services);
    if (context.mounted) {
      context.read<AnalyticsBloc>().add(const LoadAnalyticsOverview());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.dashboard,
            style: GoogleFonts.montserrat(
                color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          BlocBuilder<AnalyticsBloc, AnalyticsState>(
            builder: (context, state) {
              if (state is AnalyticsLoaded) {
                return IconButton(
                  icon: const Icon(Icons.download_outlined,
                      color: Colors.black54),
                  tooltip: 'Export as Excel',
                  onPressed: () async {
                    try {
                      // Overview Data
                      final headers = [
                        'Metric',
                        'Value',
                        '',
                        'Metric',
                        'Value'
                      ];
                      final data = <List<dynamic>>[];

                      // Row 1
                      data.add([
                        'Total Revenue',
                        (NumberFormat.currency(symbol: 'QR ')
                            .format(state.summary.totalReceived)),
                        '',
                        // 'Total Expected',
                        // (NumberFormat.currency(symbol: 'QR ')
                        //     .format(state.summary.totalExpected))
                      ]);
                      // Row 2
                      data.add([
                        'Total Pending',
                        (NumberFormat.currency(symbol: 'QR ')
                            .format(state.summary.totalPending)),
                        '',
                        'Total Tenants',
                        state.summary.totalTenants
                      ]);
                      // Row 3 (New)
                      data.add([
                        'Vacant Rooms',
                        state.summary.totalVacantRooms,
                        '',
                        '',
                        ''
                      ]);
                      data.add(['', '', '', '', '']); // Empty row

                      // Staff Collections
                      data.add(['Staff Collections', '', '', '', '']);
                      data.add(['Staff Name', 'Amount Collected', '', '', '']);
                      for (var sc in state.staffCollections) {
                        data.add([sc.staffName, sc.totalAmount, '', '', '']);
                      }
                      data.add(['', '', '', '', '']); // Empty row

                      // Property Analytics
                      data.add(['Property Analytics', '', '', '', '']);
                      data.add([
                        'Property Name',
                        'Revenue',
                        'Occupied Units',
                        'Total Units',
                        'Occupancy Rate'
                      ]);
                      for (var pa in state.propertyAnalytics) {
                        data.add([
                          pa.name,
                          pa.revenue,
                          pa.occupiedUnits,
                          pa.totalUnits,
                          '${pa.occupancyRate.toStringAsFixed(1)}%'
                        ]);
                      }

                      await ExcelExportService.exportAndOpenFile(
                        fileName:
                            'Dashboard_Report_${DateFormat('yyyyMMdd').format(DateTime.now())}',
                        sheetName: 'Dashboard',
                        headers: headers,
                        data: data,
                      );
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to export Excel: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const DashboardNotificationAction(),
        ],
      ),
      body: BlocListener<AnalyticsBloc, AnalyticsState>(
        listener: (context, state) {
          if (state is AnalyticsLoaded) {
            if (state.operationError != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.operationError!),
                  backgroundColor: Colors.red,
                ),
              );
            }
          } else if (state is AnalyticsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<AnalyticsBloc>().add(const LoadAnalyticsOverview());
            if (PermissionHelper.hasPermission(context, 'view_properties')) {
              context.read<PropertyBloc>().add(const LoadProperties());
            }
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.overview,
                      style: GoogleFonts.montserrat(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          if (context.mounted) {
                            context.read<AnalyticsBloc>().add(
                                  LoadAnalyticsOverview(
                                    startDate: picked.start,
                                    endDate: picked.end,
                                  ),
                                );
                          }
                        }
                      },
                      icon: const Icon(Icons.date_range,
                          color: Color(0xFF2F92D0)),
                      label: Text(
                        'Filter Dates',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2F92D0),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                BlocBuilder<AnalyticsBloc, AnalyticsState>(
                  builder: (context, state) {
                    if (state is AnalyticsLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is AnalyticsLoaded) {
                      final summary = state.summary;
                      final propertyState = context.watch<PropertyBloc>().state;
                      final hasProperties = (propertyState is PropertyLoaded &&
                              propertyState.properties.isNotEmpty) ||
                          state.propertyAnalytics.isNotEmpty;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AdBannerCarousel(adType: 'property_manager'),
                          const SizedBox(height: 16),
                          _buildTopKpiCards(
                            context,
                            summary,
                            state.propertyAnalytics,
                          ),
                          const SizedBox(height: 24),
                          _buildLeaseSection(
                            context,
                            summary,
                            hasProperties: hasProperties,
                          ),
                          const SizedBox(height: 20),
                          _buildMaintenanceSection(
                            context,
                            summary,
                            hasProperties: hasProperties,
                          ),
                          const SizedBox(height: 24),
                          _buildQuickActions(context),
                          if (hasProperties) ...[
                            const SizedBox(height: 24),
                            DashboardCharts(
                              staffCollections: state.staffCollections,
                              propertyAnalytics: state.propertyAnalytics,
                            ),
                          ],
                        ],
                      );
                    } else if (state is AnalyticsError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${AppLocalizations.of(context)!.error}: ${state.message}',
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                context
                                    .read<AnalyticsBloc>()
                                    .add(const LoadAnalyticsOverview());
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopKpiCards(
    BuildContext context,
    TenantSummaryModel summary,
    List<PropertyAnalyticsModel> propertyAnalytics,
  ) {
    return BlocBuilder<PropertyBloc, PropertyState>(
      builder: (context, propertyState) {
        var totalProperties = propertyAnalytics.length.toString();
        var vacantPropertiesCount = propertyAnalytics
            .where((property) => property.totalUnits > property.occupiedUnits)
            .length;
        var vacantUnitsLabel = propertyAnalytics.isEmpty
            ? '0 Vacant Units'
            : '${summary.totalVacantRooms} Vacant Units';
        if (propertyState is PropertyLoaded &&
            propertyState.properties.isNotEmpty) {
          totalProperties = propertyState.properties.length.toString();
          vacantPropertiesCount =
              propertyState.properties.where((p) => p.hasVacantRooms).length;
          vacantUnitsLabel = propertyState.properties.isEmpty
              ? '0 Vacant Units'
              : '${summary.totalVacantRooms} Vacant Units';
        }

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                title: 'Properties',
                value: totalProperties,
                icon: Icons.apartment_rounded,
                iconColor: const Color(0xFF2F92D0),
                trend:
                    PermissionHelper.hasPermission(context, 'view_properties')
                        ? 'Manage Properties'
                        : 'Portfolio overview',
                onTap:
                    PermissionHelper.hasPermission(context, 'view_properties')
                        ? () =>
                            Navigator.pushNamed(context, AppRoutes.properties)
                        : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                title: 'Vacant Properties',
                value: '$vacantPropertiesCount',
                icon: Icons.home_work_outlined,
                iconColor: Colors.amber.shade800,
                trend: vacantUnitsLabel,
                onTap:
                    PermissionHelper.hasPermission(context, 'view_properties')
                        ? () {
                            Navigator.pushNamed(context, AppRoutes.properties);
                            context.read<PropertyBloc>().add(
                                  const LoadProperties(vacantOnly: true),
                                );
                          }
                        : null,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required String trend,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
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
                Icon(icon, color: iconColor, size: 26),
                if (onTap != null)
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 12, color: Color(0xFF2F92D0)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.montserrat(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF222222),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF717171),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F7),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFEBEBEB), width: 0.8),
              ),
              child: Text(
                trend,
                style: GoogleFonts.montserrat(
                  fontSize: 10,
                  color: iconColor,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final hasQuickActions = [
      'add_properties',
      'add_tenants',
      'view_enquiries',
      'view_departments',
    ].any((permission) => PermissionHelper.hasPermission(context, permission));
    if (!hasQuickActions) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.montserrat(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF222222),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (PermissionHelper.hasPermission(context, 'add_properties'))
              _buildActionBtn(context, Icons.add_home_work_outlined,
                  'Add Property', AppRoutes.addProperty),
            if (PermissionHelper.hasPermission(context, 'add_tenants'))
              _buildActionBtn(context, Icons.person_add_alt_1_outlined,
                  'Add Tenant', AppRoutes.addPerson),
            if (PermissionHelper.hasPermission(context, 'view_enquiries'))
              _buildActionBtn(context, Icons.question_answer_outlined,
                  'Enquiries', AppRoutes.enquiries),
            if (PermissionHelper.hasPermission(context, 'view_departments'))
              _buildActionBtn(context, Icons.corporate_fare_outlined,
                  'Departments', AppRoutes.departments),
          ],
        ),
      ],
    );
  }

  Widget _buildActionBtn(
      BuildContext context, IconData icon, String label, String? route) {
    return InkWell(
      onTap: () {
        if (route != null) {
          Navigator.pushNamed(context, route);
        } else {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Coming soon')));
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: const Color(0xFF2F92D0), size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF222222),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaseSection(
    BuildContext context,
    TenantSummaryModel summary, {
    required bool hasProperties,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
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
              Row(
                children: [
                  const Icon(Icons.description_outlined,
                      color: Color(0xFF2F92D0), size: 22),
                  const SizedBox(width: 10),
                  Text(
                    'Lease Management',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF222222),
                    ),
                  ),
                ],
              ),
              if (PermissionHelper.hasPermission(context, 'view_tenants'))
                InkWell(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.renewals),
                  child: Row(
                    children: [
                      Text(
                        'Renewals',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2F92D0),
                        ),
                      ),
                      const Icon(Icons.chevron_right,
                          size: 16, color: Color(0xFF2F92D0)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (hasProperties)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Active Contracts',
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            color: const Color(0xFF717171),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${summary.totalTenants} Tenants Under Lease',
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF222222),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 30,
                    width: 1,
                    color: const Color(0xFFEBEBEB),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Occupied Units',
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            color: const Color(0xFF717171),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${summary.totalOccupiedRooms} / ${summary.totalRooms} Units',
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF222222),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            _buildNoPropertyDataMessage('Add a property to see lease metrics.'),
          const SizedBox(height: 14),
          if (PermissionHelper.hasPermission(context, 'add_tenants') ||
              PermissionHelper.hasPermission(context, 'view_tenants'))
            Row(
              children: [
                if (PermissionHelper.hasPermission(context, 'add_tenants'))
                  Expanded(
                    flex: 3,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.createLease),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Create New Lease'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F92D0),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor:
                            const Color(0xFF2F92D0).withValues(alpha: 0.3),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                if (PermissionHelper.hasPermission(context, 'add_tenants') &&
                    PermissionHelper.hasPermission(context, 'view_tenants'))
                  const SizedBox(width: 10),
                if (PermissionHelper.hasPermission(context, 'view_tenants'))
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.renewals),
                      icon: const Icon(Icons.autorenew_rounded, size: 18),
                      label: const Text('Renewals'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2F92D0),
                        side: const BorderSide(
                            color: Color(0xFF2F92D0), width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceSection(
    BuildContext context,
    TenantSummaryModel summary, {
    required bool hasProperties,
  }) {
    final hasActiveRequests =
        hasProperties && summary.totalPendingRepairs > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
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
              Row(
                children: [
                  Icon(
                    Icons.home_repair_service_outlined,
                    color: hasActiveRequests
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF2F92D0),
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Services',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF222222),
                    ),
                  ),
                ],
              ),
              if (PermissionHelper.hasPermission(context, 'view_repairs'))
                InkWell(
                  onTap: () => _openServices(context),
                  child: Row(
                    children: [
                      Text(
                        'View All',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2F92D0),
                        ),
                      ),
                      const Icon(Icons.chevron_right,
                          size: 16, color: Color(0xFF2F92D0)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Uncolored clean neutral status strip (No pastel noise)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: !hasProperties
                                  ? const Color(0xFF9CA3AF)
                                  : hasActiveRequests
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            !hasProperties
                                ? 'No property data available'
                                : hasActiveRequests
                                    ? '${summary.totalPendingRepairs} Active Service Requests'
                                    : 'No Open Service Requests',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF222222),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        !hasProperties
                            ? 'Add a property to see service requests'
                            : hasActiveRequests
                                ? 'Repair and extra service requests need follow-up'
                                : 'No open repair or extra service requests',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: const Color(0xFF717171),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (PermissionHelper.hasPermission(context, 'view_repairs'))
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openServices(context),
                icon: const Icon(Icons.home_repair_service_outlined, size: 18),
                label: Text(
                  !hasProperties
                      ? 'View Services'
                      : hasActiveRequests
                          ? 'Manage Service Requests'
                          : 'View Services History',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F92D0),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: const Color(0xFF2F92D0).withValues(alpha: 0.3),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: GoogleFonts.montserrat(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNoPropertyDataMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
      ),
      child: Text(
        message,
        style: GoogleFonts.montserrat(
          fontSize: 12,
          color: const Color(0xFF717171),
        ),
      ),
    );
  }
}
