/// Build-time settings, passed with `--dart-define` (see docs/README.md):
///
///   flutter run --dart-define=APP_ENV=staging --dart-define=API_BASE_URL=https://staging-api.theartistry360.com
///
/// With no defines the app runs on demo data (USE_MOCKS=true), the same way
/// the websites run on mocks until the API is live.
class Env {
  const Env._();

  static const String name = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://api.theartistry360.com');
  static const bool useMocks = bool.fromEnvironment('USE_MOCKS', defaultValue: true);

  /// The websites, for everything the app links out to (SRS E-06, E-07):
  /// voting, academy, legal pages and account tasks done on the web.
  static const String webBaseUrl = String.fromEnvironment('WEB_BASE_URL', defaultValue: 'https://theartistry360.com');
  static const String streamWebUrl = String.fromEnvironment('STREAM_WEB_URL', defaultValue: 'https://stream.theartistry360.com');

  static String get apiRoot => '$apiBaseUrl/api/v1';
  static bool get isProd => name == 'prod';
}
