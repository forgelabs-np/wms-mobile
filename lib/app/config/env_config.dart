/// Runtime environment configuration.
///
/// The backend base URL (docs/auth-endpoints) can be overridden at build time:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:6969
///
/// Defaults to `http://localhost:6969`. Note `localhost` only reaches the
/// backend on the same machine — use `http://10.0.2.2:6969` for the Android
/// emulator, or your machine's LAN IP for a physical device.
class EnvConfig {
  EnvConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:6969',
  );
}
