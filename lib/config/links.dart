// ─── Web Links ────────────────────────────────────────────────────
import 'package:url_launcher/url_launcher.dart';

import 'package:artistry360_stream/config/environment.dart';

/// Things that live on the websites, which the app links out to (SRS E-06):
/// voting, the academy, and the legal pages. Never checkout (reader app).
abstract final class WebLinks {
  static Uri voting() => Uri.parse('${WebUrls.main}/voting');
  static Uri academy() => Uri.parse('${WebUrls.main}/classes');
  static Uri legal(String doc) => Uri.parse('${WebUrls.stream}/legal/$doc');
  /// A title's public page, for sharing: it opens the app once deep links are on.
  static Uri title(String id) => Uri.parse('${WebUrls.stream}/title/${Uri.encodeComponent(id)}');
  static Uri forgotPassword() => Uri.parse('${WebUrls.stream}/forgot-password');

  /// Opens in the in-app browser, so the member comes straight back.
  static Future<void> open(Uri uri) => launchUrl(uri, mode: LaunchMode.inAppBrowserView);

  /// Hands the link to the app that owns it (WhatsApp for the community card).
  static Future<void> openApp(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

  /// The store's own subscriptions screen, where store-bought plans are
  /// changed or cancelled (Apple and Google allow nothing else).
  static Uri storeSubscriptions({required bool apple, String? productId}) => apple
      ? Uri.parse('https://apps.apple.com/account/subscriptions')
      : Uri.https('play.google.com', '/store/account/subscriptions', {
          'package': 'com.theartistry360.artistry360_stream',
          'sku': ?productId,
        });

  // ── Support (the same contacts as the legal pages) ──
  static Uri supportEmail({String subject = 'Help with the Artistry360 app'}) =>
      Uri(scheme: 'mailto', path: 'theartistry360@gmail.com', query: 'subject=${Uri.encodeComponent(subject)}');
  static Uri supportWhatsApp() => Uri.parse('https://wa.me/256773897080');
}
