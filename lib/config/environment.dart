// ─── Environment ──────────────────────────────────────────────────
// Which backend the app talks to. One entry point per flavor picks it:
//   main_development.dart → demo data on the device (no server needed)
//   main_staging.dart     → the staging API
//   main.dart             → production (what the stores ship)
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'environment.g.dart';

enum Flavor {
  development(apiBaseUrl: '', useDemoData: true),
  staging(apiBaseUrl: 'https://staging-api.theartistry360.com', useDemoData: false),
  production(apiBaseUrl: 'https://api.theartistry360.com', useDemoData: false);

  const Flavor({required this.apiBaseUrl, required this.useDemoData});

  final String apiBaseUrl;

  /// Repositories read assets/demo/ instead of the API. Never in production.
  final bool useDemoData;

  String get apiRoot => '$apiBaseUrl/api/v1';
}

/// The running flavor. Defaults to production, so forgetting to choose can
/// never ship demo sign-in; the development and staging entry points override it.
@Riverpod(keepAlive: true)
Flavor flavor(Ref ref) => Flavor.production;

/// The websites the app links out to (SRS E-06, E-07).
abstract final class WebUrls {
  static const main = 'https://theartistry360.com';
  static const stream = 'https://stream.theartistry360.com';
}
