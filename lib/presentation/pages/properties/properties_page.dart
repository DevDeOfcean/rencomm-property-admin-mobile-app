import 'dart:async';
import 'package:admin_mobile_app/core/utils/permission_helper.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/searchable_dropdown.dart';
import '../../blocs/property/property_bloc.dart';
import '../../../core/models/property_model.dart';
import '../../../core/routes/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import 'edit_property_page.dart';
import 'manage_floors_rooms_page.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/app_entity_action_menu.dart';
import '../../widgets/property_media_widgets.dart';

class PropertiesPage extends StatefulWidget {
  const PropertiesPage({super.key});

  @override
  State<PropertiesPage> createState() => _PropertiesPageState();
}

class _PropertiesPageState extends State<PropertiesPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCreatorId;
  String? _selectedCreatorName;
  String? _selectedCity;
  String? _selectedStatus;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final state = context.read<PropertyBloc>().state;
    if (state is PropertyInitial) {
      context.read<PropertyBloc>().add(const LoadProperties());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      setState(() => _searchQuery = value);
      final currentState = context.read<PropertyBloc>().state;
      bool currentVacant = false;
      if (currentState is PropertyLoaded) {
        currentVacant = currentState.vacantOnly;
      }
      context.read<PropertyBloc>().add(
            LoadProperties(
              search: value.trim().isEmpty ? null : value.trim(),
              createdById: _selectedCreatorId,
              vacantOnly: currentVacant,
            ),
          );
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() => _searchQuery = '');
    final currentState = context.read<PropertyBloc>().state;
    bool currentVacant = false;
    if (currentState is PropertyLoaded) {
      currentVacant = currentState.vacantOnly;
    }
    context.read<PropertyBloc>().add(
          LoadProperties(
            createdById: _selectedCreatorId,
            vacantOnly: currentVacant,
          ),
        );
  }

  void _applyFilters({
    String? createdById,
    String? creatorName,
    bool? vacantOnly,
    String? city,
    String? status,
  }) {
    final currentState = context.read<PropertyBloc>().state;
    bool currentVacant = vacantOnly ??
        (currentState is PropertyLoaded ? currentState.vacantOnly : false);

    setState(() {
      _selectedCreatorId = createdById;
      _selectedCreatorName = creatorName;
      _selectedCity = city;
      _selectedStatus = status;
    });

    // In a real app, you would pass city and status to LoadProperties event
    context.read<PropertyBloc>().add(
          LoadProperties(
            search: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
            createdById: createdById,
            vacantOnly: currentVacant,
          ),
        );
  }

  void _showFilterSheet(BuildContext context, List<PropertyModel> properties) {
    final Map<String, String> creators = {};
    for (final p in properties) {
      if (p.createdById != null && p.createdByName != null) {
        creators[p.createdById!] = p.createdByName!;
      }
    }

    String? tempCreatorId = _selectedCreatorId;
    String? tempCreatorName = _selectedCreatorName;
    String? tempCity = _selectedCity;
    String? tempStatus = _selectedStatus;
    bool tempVacantOnly = false;

    final currentState = context.read<PropertyBloc>().state;
    if (currentState is PropertyLoaded) {
      tempVacantOnly = currentState.vacantOnly;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              top: 12,
              left: 24,
              right: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filters',
                      style: GoogleFonts.montserrat(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setModalState(() {
                          tempCreatorId = null;
                          tempCreatorName = null;
                          tempCity = null;
                          tempStatus = null;
                          tempVacantOnly = false;
                        });
                      },
                      child: Text(
                        'Reset All',
                        style: GoogleFonts.montserrat(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: Text(
                    AppLocalizations.of(context)!.vacant,
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'Show only properties with vacant rooms',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                  value: tempVacantOnly,
                  activeThumbColor: Colors.blue,
                  onChanged: (value) {
                    setModalState(() {
                      tempVacantOnly = value;
                    });
                  },
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 16),
                SearchableDropdown<String>(
                  value: tempCreatorId,
                  label: 'Created By',
                  hint: 'Select Creator',
                  prefixIcon: Icons.person_outline,
                  items: {
                    null: 'All Creators',
                    ...creators,
                  },
                  onChanged: (value) {
                    setModalState(() {
                      tempCreatorId = value;
                      tempCreatorName = value != null ? creators[value] : null;
                    });
                  },
                ),
                const SizedBox(height: 16),
                SearchableDropdown<String>(
                  value: tempCity,
                  label: 'City',
                  hint: 'Filter by City',
                  prefixIcon: Icons.location_city,
                  items: const {
                    null: 'All Cities',
                    'Doha': 'Doha',
                    'The Pearl': 'The Pearl',
                    'Lusail': 'Lusail',
                    'Al Rayyan': 'Al Rayyan',
                    'Al Wakrah': 'Al Wakrah',
                  },
                  onChanged: (value) => setModalState(() => tempCity = value),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: tempStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.info_outline),
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('All Statuses')),
                    DropdownMenuItem(value: 'Active', child: Text('Active')),
                    DropdownMenuItem(
                        value: 'Inactive', child: Text('Inactive')),
                  ],
                  onChanged: (val) => setModalState(() => tempStatus = val),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _applyFilters(
                      createdById: tempCreatorId,
                      creatorName: tempCreatorName,
                      vacantOnly: tempVacantOnly,
                      city: tempCity,
                      status: tempStatus,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Apply Filters',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.properties,
            style: GoogleFonts.montserrat(
                color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocListener<PropertyBloc, PropertyState>(
        listener: (context, state) {
          if (state is PropertyOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is PropertyLoaded && state.operationError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.operationError!),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is PropertyError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: BlocBuilder<PropertyBloc, PropertyState>(
          builder: (context, state) {
            if (state is PropertyLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is PropertyLoaded) {
              // Apply filters
              var displayProperties = state.properties;
              if (_selectedCreatorId != null) {
                displayProperties = displayProperties
                    .where((p) => p.createdById == _selectedCreatorId)
                    .toList();
              }
              if (_selectedCity != null) {
                final cityLower = _selectedCity!.toLowerCase();
                displayProperties = displayProperties.where((p) {
                  final inCity = p.city != null &&
                      p.city!.toLowerCase().contains(cityLower);
                  final inAddress = p.address != null &&
                      p.address!.toLowerCase().contains(cityLower);
                  return inCity || inAddress;
                }).toList();
              }
              if (_selectedStatus != null) {
                final statusLower = _selectedStatus!.toLowerCase();
                displayProperties = displayProperties
                    .where((p) => p.status.toLowerCase() == statusLower)
                    .toList();
              }

              final hasActiveFilters = _selectedCreatorId != null ||
                  state.vacantOnly ||
                  _selectedCity != null ||
                  _selectedStatus != null;

              return Column(
                children: [
                  // Search Bar + Filter Button
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            decoration: InputDecoration(
                              hintText: 'Search by name or address…',
                              hintStyle: GoogleFonts.montserrat(
                                  fontSize: 13, color: Colors.grey[400]),
                              prefixIcon: const Icon(Icons.search,
                                  color: Color(0xFF2F92D0), size: 21),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear,
                                          color: Colors.grey),
                                      onPressed: _clearSearch,
                                    )
                                  : null,
                              filled: true,
                              fillColor: const Color(0xFFF7F7F7),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: Color(0xFFEBEBEB)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: Color(0xFFEBEBEB)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Stack(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () =>
                                  _showFilterSheet(context, state.properties),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: const Color(0xFFEBEBEB)),
                                ),
                                child: const Icon(Icons.tune,
                                    color: Color(0xFF222222), size: 20),
                              ),
                            ),
                            if (hasActiveFilters)
                              Positioned(
                                right: 6,
                                top: 6,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Colors.redAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Active Filter Pills
                  if (hasActiveFilters)
                    Container(
                      color: Colors.white,
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            if (state.vacantOnly)
                              _buildActiveFilterChip(
                                label: 'Vacant Only',
                                onDeleted: () =>
                                    _applyFilters(vacantOnly: false),
                              ),
                            if (_selectedCity != null)
                              _buildActiveFilterChip(
                                label: 'City: $_selectedCity',
                                onDeleted: () => _applyFilters(city: null),
                              ),
                            if (_selectedStatus != null)
                              _buildActiveFilterChip(
                                label: 'Status: $_selectedStatus',
                                onDeleted: () => _applyFilters(status: null),
                              ),
                            if (_selectedCreatorName != null)
                              _buildActiveFilterChip(
                                label: 'By: $_selectedCreatorName',
                                onDeleted: () => _applyFilters(
                                    createdById: null, creatorName: null),
                              ),
                            TextButton(
                              onPressed: () => _applyFilters(
                                createdById: null,
                                creatorName: null,
                                vacantOnly: false,
                                city: null,
                                status: null,
                              ),
                              child: const Text('Clear All',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.redAccent)),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Property Count Bar
                  if (displayProperties.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${displayProperties.length} ${displayProperties.length == 1 ? "Property" : "Properties"}',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          if (state.vacantOnly)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Vacant Only',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber.shade900,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                  // Property Cards List / Empty State
                  Expanded(
                    child: displayProperties.isEmpty
                        ? _buildEmptyState(
                            context,
                            _searchQuery.isNotEmpty || hasActiveFilters,
                          )
                        : _buildPropertyList(context, displayProperties),
                  ),
                ],
              );
            } else if (state is PropertyError) {
              return Center(
                child: Text(AppLocalizations.of(context)!.noPropertiesFound),
              );
            }
            return const SizedBox();
          },
        ),
      ),
      floatingActionButton:
          PermissionHelper.hasPermission(context, 'add_properties')
              ? FloatingActionButton.extended(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.addProperty);
                  },
                  label: Text(
                    'Add Property',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  icon: const Icon(Icons.add, color: Colors.white),
                  backgroundColor: const Color(0xFF2F92D0),
                  elevation: 3,
                )
              : null,
    );
  }

  Widget _buildActiveFilterChip({
    required String label,
    required VoidCallback onDeleted,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF222222),
          ),
        ),
        backgroundColor: const Color(0xFFF7F7F7),
        deleteIcon: const Icon(Icons.close, size: 14, color: Color(0xFF717171)),
        onDeleted: onDeleted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFEBEBEB)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool hasFilters) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.apartment_rounded,
                  size: 64, color: Colors.blue.shade400),
            ),
            const SizedBox(height: 20),
            Text(
              hasFilters ? 'No Matching Properties' : 'No Properties Found',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? 'Try adjusting your search query or filters to find what you are looking for.'
                  : 'Get started by creating your first property using the button below.',
              style: GoogleFonts.montserrat(
                fontSize: 13,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            if (hasFilters) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () {
                  _clearSearch();
                  _applyFilters(
                    createdById: null,
                    creatorName: null,
                    vacantOnly: false,
                    city: null,
                    status: null,
                  );
                },
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Reset All Filters'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue.shade700,
                  side: BorderSide(color: Colors.blue.shade300),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyList(
      BuildContext context, List<PropertyModel> properties) {
    return RefreshIndicator(
      color: Colors.blue,
      onRefresh: () async {
        context.read<PropertyBloc>().add(LoadProperties(
              search: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
              createdById: _selectedCreatorId,
            ));
      },
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 80),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: 220,
        ),
        itemCount: properties.length,
        itemBuilder: (context, index) {
          final property = properties[index];
          return _buildPropertyCard(context, property);
        },
      ),
    );
  }

  Widget _buildPropertyCard(BuildContext context, PropertyModel property) {
    final rooms = [
      ...property.rooms,
      for (final floor in property.floors) ...floor.rooms,
    ];
    final totalRooms = rooms.length;
    final occupiedRooms = rooms
        .where((room) =>
            room.activeTenantsCount > 0 ||
            room.status.toLowerCase() == 'occupied')
        .length;
    final totalTenants = rooms.fold<int>(
      0,
      (count, room) =>
          count +
          (room.activeTenantsCount > 0
              ? room.activeTenantsCount
              : room.status.toLowerCase() == 'occupied'
                  ? 1
                  : 0),
    );
    final totalVacantRooms = (totalRooms - occupiedRooms).clamp(0, totalRooms);
    final bool isActive = property.status.toLowerCase() == 'active';

    final String locationText = [
      if (property.address != null && property.address!.trim().isNotEmpty)
        property.address!.trim(),
      if (property.city != null && property.city!.trim().isNotEmpty)
        property.city!.trim(),
    ].join(', ');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.propertyDetails,
                arguments: property);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(14)),
                    child: property.images.isNotEmpty
                        ? SizedBox(
                            height: 72,
                            width: double.infinity,
                            child: PropertyMediaThumbnail(
                              source: property.images.first,
                            ),
                          )
                        : _buildImageFallback(property),
                  ),
                  Positioned(
                    top: 7,
                    left: 7,
                    child: _buildCardBadge(property.type.toUpperCase()),
                  ),
                  Positioned(
                    top: 5,
                    right: 6,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildCardBadge(isActive ? 'Active' : 'Inactive'),
                        const SizedBox(width: 4),
                        SizedBox(
                          width: 30,
                          height: 30,
                          child: _buildActionsMenu(property),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 7, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        property.name,
                        style: GoogleFonts.montserrat(
                          color: const Color(0xFF222222),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (locationText.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          locationText,
                          style: GoogleFonts.montserrat(
                            color: const Color(0xFF717171),
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 4),
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _buildCompactStatItem(
                                      totalRooms,
                                      'Rooms',
                                    ),
                                  ),
                                  const VerticalDivider(
                                    width: 1,
                                    thickness: 1,
                                    color: Color(0xFFEEEEEE),
                                  ),
                                  Expanded(
                                    child: _buildCompactStatItem(
                                      property.floors.length,
                                      'Floors',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(
                              height: 1,
                              color: Color(0xFFEEEEEE),
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _buildCompactStatItem(
                                      totalTenants,
                                      'Tenants',
                                    ),
                                  ),
                                  const VerticalDivider(
                                    width: 1,
                                    thickness: 1,
                                    color: Color(0xFFEEEEEE),
                                  ),
                                  Expanded(
                                    child: _buildCompactStatItem(
                                      totalVacantRooms,
                                      'Vacant',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: GoogleFonts.montserrat(
          color: const Color(0xFF222222),
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildCompactStatItem(int count, String label) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style: GoogleFonts.montserrat(
              color: const Color(0xFF222222),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: GoogleFonts.montserrat(
              color: const Color(0xFF717171),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageFallback(PropertyModel property) {
    return Container(
      height: 72,
      width: double.infinity,
      color: const Color(0xFFF0F4F8),
      alignment: Alignment.center,
      child: Text(
        property.type.toUpperCase(),
        style: GoogleFonts.montserrat(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF8A96A3),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildActionsMenu(PropertyModel property) {
    final isActive = property.status == 'Active';
    return AppEntityActionMenu(
      iconColor: const Color(0xFF222222),
      onView: () {
        Navigator.pushNamed(context, AppRoutes.propertyDetails,
            arguments: property);
      },
      viewLabel: 'View Details',
      onEdit: PermissionHelper.hasPermission(context, 'edit_properties')
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditPropertyPage(property: property),
                ),
              );
            }
          : null,
      editLabel: 'Edit Property',
      isActive: isActive,
      onToggleStatus: PermissionHelper.hasPermission(context, 'edit_properties')
          ? () {
        if (isActive) {
          if (property.hasActiveTenants) {
            _showCannotInactivateDialog(context);
          } else {
            _showActionDialog(property, 'Inactivate',
                'Are you sure you want to inactivate "${property.name}"?');
          }
        } else {
          _showActionDialog(property, 'Activate',
              'Are you sure you want to activate "${property.name}"?');
        }
            }
          : null,
      customActions: [
        if (PermissionHelper.hasPermission(context, 'edit_properties'))
          AppActionMenuItem(
          label: 'Manage Floors & Units',
          icon: Icons.dashboard_customize_outlined,
          color: Colors.teal[700],
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ManageFloorsRoomsPage(property: property),
              ),
            );
          },
        ),
        if (PermissionHelper.hasPermission(context, 'edit_properties'))
          AppActionMenuItem(
          label: 'Add Floor',
          icon: Icons.layers_outlined,
          color: Colors.blueGrey[700],
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ManageFloorsRoomsPage(
                  property: property,
                  openAddFloorOnLaunch: true,
                ),
              ),
            );
          },
        ),
        if (PermissionHelper.hasPermission(context, 'edit_properties'))
          AppActionMenuItem(
          label: 'Add Room',
          icon: Icons.meeting_room_outlined,
          color: Colors.blueGrey[700],
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ManageFloorsRoomsPage(
                  property: property,
                  openAddRoomOnLaunch: true,
                ),
              ),
            );
          },
        ),
      ],
      onDelete: PermissionHelper.hasPermission(context, 'delete_properties')
          ? () {
        _showActionDialog(property, 'Delete',
            'Are you sure you want to permanently delete "${property.name}"? This action cannot be undone.',
            isDestructive: true);
            }
          : null,
      deleteLabel: 'Delete Property',
    );
  }

  void _showCannotInactivateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  color: Colors.orange, size: 28),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Cannot Inactivate',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: const Text(
          'Cannot inactivate this property because there are active tenants occupying units. Please vacate or reassign all tenants before setting the property to inactive.',
          style: TextStyle(fontSize: 14, color: Colors.black87),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showActionDialog(
      PropertyModel property, String actionTitle, String content,
      {bool isDestructive = false}) {
    ConfirmationDialog.show(
      context: context,
      title: actionTitle,
      content: content,
      confirmText: actionTitle,
      cancelText: 'Cancel',
      isDestructive: isDestructive,
      onConfirm: () {
        if (actionTitle == 'Delete') {
          context.read<PropertyBloc>().add(DeleteProperty(property.id));
        } else if (actionTitle == 'Activate' || actionTitle == 'Inactivate') {
          if (actionTitle == 'Inactivate' && property.hasActiveTenants) {
            _showCannotInactivateDialog(context);
            return;
          }
          final newStatus = actionTitle == 'Activate' ? 'Active' : 'Inactive';
          final updatedData = property.toJson();
          updatedData['status'] = newStatus;
          context
              .read<PropertyBloc>()
              .add(UpdateProperty(property.id, updatedData));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('$actionTitle action dispatched (Mocked)')));
        }
      },
    );
  }
}
