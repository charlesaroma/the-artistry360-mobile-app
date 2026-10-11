// ─── Routes ───────────────────────────────────────────────────────
// Every path in the app, in one place. They match the stream site's URLs
// (/title/:id, /films?tab=), so shared links can open the app later.

abstract final class Routes {
  static const splash = '/splash';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const phone = '/sign-in/phone';
  static const forgotPassword = '/forgot-password';

  /// Pages a signed-out visitor may open.
  static bool isPublic(String path) => {signIn, signUp, phone, forgotPassword}.contains(path) || path.startsWith('/legal/');
  static const home = '/';
  static const search = '/search';
  static const films = '/films';
  static const myList = '/my-list';
  static const account = '/account';
  static const plans = '/plans';

  // Account sections (under the Account tab, so the tabs stay).
  static const membership = '/account/membership';
  static const profile = '/account/profile';
  static const devices = '/account/devices';
  static const playback = '/account/playback';
  static const notifications = '/account/notifications';
  static const activity = '/account/activity';
  static const privacy = '/account/privacy';
  static const help = '/account/help';
  static const legalList = '/account/legal';
  static const about = '/account/about';

  /// A legal page, shown in the app: terms, privacy, refunds, community,
  /// cookies, copyright.
  static String legal(String doc) => '/legal/${Uri.encodeComponent(doc)}';

  static String title(String id) => '/title/${Uri.encodeComponent(id)}';

  /// The player for a film, or one episode of a series. [fromStart] plays from
  /// 0:00 instead of the saved place (`t=0`, the same as the website).
  static String watch(String id, {String? episodeId, bool fromStart = false}) {
    final query = {'ep': ?episodeId, if (fromStart) 't': '0'};
    return Uri(path: '/watch/${Uri.encodeComponent(id)}', queryParameters: query.isEmpty ? null : query).toString();
  }

  /// The Films tab showing [tab] (`films`, `series`…), filtered by genre
  /// (category ids) and access (`free`, `subscription`, `ppv`).
  static String filmsWith({String tab = '', List<String> genres = const [], List<String> access = const [], String? sort}) {
    final q = <String, String>{
      if (tab.isNotEmpty) 'tab': tab,
      if (genres.isNotEmpty) 'genre': genres.join(','),
      if (access.isNotEmpty) 'access': access.join(','),
      'sort': ?sort,
    };
    return Uri(path: films, queryParameters: q.isEmpty ? null : q).toString();
  }
}
