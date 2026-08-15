/// App-wide constants (storage keys, shared labels).
class AppConstants {
  AppConstants._();

  /// Secure storage keys, namespaced per feature.
  static const String storageAccessToken = 'wms.auth.access_token';
  static const String storageRefreshToken = 'wms.auth.refresh_token';
  static const String storageSession = 'wms.auth.session';
}
