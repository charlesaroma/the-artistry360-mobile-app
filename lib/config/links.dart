// ─── Web Links ────────────────────────────────────────────────────
import 'package:url_launcher/url_launcher.dart';

import 'package:artistry360_stream/config/environment.dart';

/// Things that live on the websites, which the app links out to (SRS E-06):
/// voting, the academy, and the legal pages. Never checkout (reader app).
abstract final class WebLinks {
  static Uri voting() => Uri.parse('${WebUrls.main}/voting');
  static Uri academy() => Uri.parse('${WebUrls.main}/classes');
  static Uri legal(String doc) => Uri.parse('${WebUrls.stream}/legal/$doc');
  static Uri forgotPassword() => Uri.parse('${WebUrls.stream}/forgot-password');

  /// Opens in the in-app browser, so the member comes straight back.
  static Future<void> open(Uri uri) => launchUrl(uri, mode: LaunchMode.inAppBrowserView);

  /// Hands the link to the app that owns it (WhatsApp for the community card).
  static Future<void> openApp(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
}
