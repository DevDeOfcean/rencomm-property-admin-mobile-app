class RolePermissions {
  RolePermissions._();

  static const Map<String, List<String>> groups = {
    'Dashboard & Analytics': ['view_analytics'],
    'Properties': [
      'view_properties',
      'add_properties',
      'edit_properties',
      'delete_properties',
    ],
    'Tenants': [
      'view_tenants',
      'add_tenants',
      'edit_tenants',
      'delete_tenants',
    ],
    'Staff': [
      'view_staffs',
      'add_staffs',
      'edit_staffs',
      'delete_staffs',
    ],
    'Payments': [
      'view_payments',
      'add_payments',
      'edit_payments',
      'delete_payments',
    ],
    'Repairs & Services': [
      'view_repairs',
      'create_repairs',
      'edit_repairs',
      'assign_repairs',
      'delete_repairs',
    ],
    'Departments': ['view_departments', 'manage_departments'],
    'Roles & Settings': [
      'view_roles',
      'add_roles',
      'edit_roles',
      'delete_roles',
      'manage_roles',
      'change_password',
    ],
    'Expenses': ['manage_expenses'],
    'Enquiries': ['view_enquiries', 'manage_enquiries'],
    'Amenities': [
      'view_amenities',
      'add_amenities',
      'edit_amenities',
      'delete_amenities',
    ],
  };
}
