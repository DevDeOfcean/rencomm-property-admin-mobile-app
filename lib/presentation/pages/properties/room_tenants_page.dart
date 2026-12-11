import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/models/property_model.dart';
import '../../../core/models/tenant_model.dart';
import '../../../core/routes/app_routes.dart';

class RoomTenantsPage extends StatelessWidget {
  final PropertyModel property;
  final RoomModel room;

  const RoomTenantsPage({
    super.key,
    required this.property,
    required this.room,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Room ${room.number} Tenants',
          style: GoogleFonts.montserrat(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: room.tenants.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Text(
                '${room.tenants.length} tenants are registered to Room ${room.number} at ${property.name}.',
                style: GoogleFonts.montserrat(
                  color: const Color(0xFF1E40AF),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }

          final tenantIndex = index - 1;
          final tenant = room.tenants[tenantIndex];
          return _buildTenantCard(context, tenant, tenantIndex);
        },
      ),
    );
  }

  Widget _buildTenantCard(
    BuildContext context,
    RoomTenantModel tenant,
    int tenantIndex,
  ) {
    final currency = property.currency ?? 'QR';
    final isActive = tenant.status.toLowerCase() == 'active';

    return Card(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.blue.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Co-Tenant ${tenantIndex + 1} of ${room.tenants.length}',
                    style: GoogleFonts.montserrat(
                      color: Colors.blue[700],
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isActive ? Colors.green : Colors.orange)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tenant.status.toUpperCase(),
                    style: TextStyle(
                      color: isActive
                          ? Colors.green.shade800
                          : Colors.orange.shade800,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue.withValues(alpha: 0.12),
                  child: Text(
                    tenant.name.isEmpty ? 'T' : tenant.name[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tenant.name,
                        style: GoogleFonts.montserrat(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (tenant.email?.isNotEmpty == true)
                        Text(
                          tenant.email!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Call tenant',
                  onPressed: tenant.phone.isEmpty
                      ? null
                      : () => launchUrl(Uri(scheme: 'tel', path: tenant.phone)),
                  icon: const Icon(Icons.phone, color: Colors.blue),
                ),
              ],
            ),
            if (tenant.qatarId?.isNotEmpty == true) ...[
              const Divider(height: 24),
              Text(
                'Qatar ID: ${tenant.qatarId}',
                style: GoogleFonts.montserrat(
                  color: Colors.indigo[700],
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if ((tenant.rentAmount ?? 0) > 0 ||
                (tenant.securityDeposit ?? 0) > 0) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  if ((tenant.rentAmount ?? 0) > 0)
                    Text(
                      'Rent: $currency ${tenant.rentAmount!.toStringAsFixed(0)} / mo',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if ((tenant.securityDeposit ?? 0) > 0)
                    Text(
                      'Deposit: $currency ${tenant.securityDeposit!.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ],
            if (tenant.contractStartDate != null ||
                tenant.contractEndDate != null) ...[
              const SizedBox(height: 8),
              Text(
                [
                  if (tenant.contractStartDate != null)
                    'Start: ${tenant.contractStartDate!.split('T').first}',
                  if (tenant.contractEndDate != null)
                    'End: ${tenant.contractEndDate!.split('T').first}',
                ].join('   •   '),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.personDetails,
                  arguments: _toTenantModel(tenant),
                ),
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('View Full Tenant Profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  TenantModel _toTenantModel(RoomTenantModel tenant) {
    return TenantModel(
      id: tenant.id,
      name: tenant.name,
      phone: tenant.phone,
      email: tenant.email,
      qatarId: tenant.qatarId,
      assignedPropertyId: property.id,
      assignedRoomId: room.id,
      rentAmount: tenant.rentAmount ?? 0,
      securityDeposit: tenant.securityDeposit ?? 0,
      status: tenant.status,
      contractStartDate: tenant.contractStartDate != null
          ? DateTime.tryParse(tenant.contractStartDate!) ?? DateTime.now()
          : DateTime.now(),
      contractEndDate: tenant.contractEndDate != null
          ? DateTime.tryParse(tenant.contractEndDate!)
          : null,
    );
  }
}
