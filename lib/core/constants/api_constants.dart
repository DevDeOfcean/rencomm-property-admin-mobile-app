class ApiConstants {
  // Base URL - Update this with your backend URL
  // Use 192.168.1.3 for Physical Device connected to the same Wi-Fi
  // Primary: Direct USB reverse tunnel (127.0.0.1:5001)
  static const String usbServerUrl = 'http://127.0.0.1:5001';
  // The launch script supplies the current development machine Wi-Fi address.
  static const String wifiServerUrl = String.fromEnvironment(
    'API_WIFI_SERVER_URL',
    defaultValue: 'http://192.168.1.7:5001',
  );

  static String serverUrl = usbServerUrl;

  static String get baseUrl => '$serverUrl/api';

  static void toggleFallback() {
    if (serverUrl == usbServerUrl) {
      serverUrl = wifiServerUrl;
    } else {
      serverUrl = usbServerUrl;
    }
  }

  // Auth endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String getMe = '/auth/me';
  static const String refreshToken = '/auth/refresh';
  static const String propertyAdminRegister = '/auth/property-admin/register';
  static const String propertyAdminLogin = '/auth/property-admin/login';
  static const String pendingPropertyAdmin =
      '/auth/property-admin/pending-registration';

  // Property endpoints
  static const String properties = '/properties';

  // Tenant endpoints
  static const String tenants = '/tenants';
  static String tenantDocuments(String tenantId) =>
      '/tenants/$tenantId/documents';

  // Staff endpoints
  static const String staff = '/staff';
  static const String roles = '/roles';

  // Payment endpoints
  static const String payments = '/tenant-payments';
  static const String paymentReceipt = '/tenant-payments/receipt';

  // Repair & Maintenance endpoints
  static const String repairs = '/maintenance';

  // Analytics endpoints
  static const String analyticsStaffCollections =
      '/analytics/staff-collections';
  static const String analyticsTenantSummary = '/analytics/tenant-summary';
  static const String analyticsPaymentHistory = '/analytics/payment-history';
  static const String analyticsPropertyAnalytics =
      '/analytics/property-analytics';

  // Settings endpoints
  static const String settings = '/settings';
  static const String settingsLogo = '/settings/logo';

  // Advertisement endpoints
  static const String ads = '/ads';

  // Headers
  static Map<String, String> getHeaders(String? token) {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}
