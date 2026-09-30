// ─── Routes ───────────────────────────────────────────────────────
// Every path in the app, in one place. They match the stream site's URLs
// (/title/:id), so shared links can open the app later.

abstract final class Routes {
  static const splash = '/splash';
  static const signIn = '/sign-in';
  static const home = '/';
  static const search = '/search';
  static const account = '/account';

  static String title(String id) => '/title/${Uri.encodeComponent(id)}';
}
