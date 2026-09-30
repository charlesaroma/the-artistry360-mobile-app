import 'package:url_launcher/url_launcher.dart';

import 'env/env.dart';

/// Things that live on the websites, which the app links out to (SRS E-06):
/// voting, the academy, and the legal pages. Never checkout (reader app).
class WebLinks {
  const WebLinks._();

  static Uri voting() => Uri.parse('${Env.webBaseUrl}/voting');
  static Uri academy() => Uri.parse('${Env.webBaseUrl}/classes');
  static Uri legal(String doc) => Uri.parse('${Env.streamWebUrl}/legal/$doc');
  static Uri forgotPassword() => Uri.parse('${Env.streamWebUrl}/forgot-password');

  /// Opens in the in-app browser, so the member comes straight back.
  static Future<void> open(Uri uri) => launchUrl(uri, mode: LaunchMode.inAppBrowserView);
}
