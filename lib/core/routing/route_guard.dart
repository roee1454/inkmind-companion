import '../auth/session.dart';

abstract final class Paths {
  static const splash = '/splash';
  static const setup = '/setup';
  static const login = '/login';
  static const invite = '/invite';
  /// Where the web app comes back from Google's consent page, with a one-time `code` or an `error`.
  static const googleReturn = '/auth/google';
  static const onboarding = '/onboarding';
  /// Offered once after a member's first sign-in: Face ID or a fingerprint for the next one.
  static const biometric = '/biometric';
  /// A phone opens on the conversations; a computer opens on [home]. [landingFor] picks between them.
  static const landing = chats;
  /// The home page of a computer. A phone that opens it is sent to the conversations.
  static const home = '/home';
  static const chats = '/chats';
  static const calendar = '/calendar';
  static const customers = '/customers';
  static const projects = '/projects';
  static const payments = '/payments';
  static const notifications = '/notifications';
  static const team = '/team';
  /// Everything that waits for a person (decision cards, handovers, drafts): a page over the inbox.
  static const decisions = '/chats/decisions';

  /// The WhatsApp chats from before the studio worked here.
  static const history = '/chats/history';

  /// The old address of the decision cards; notifications of the server still link here, and it opens [decisions].
  static const botCards = '/bot-cards';
  static const waitlist = '/waitlist';
  static const closures = '/closures';
  /// What the new customers of a period did; owners and admins only.
  static const analytics = '/analytics';
  static const settings = '/settings';
  static const playground = '/playground';
}

/// The part of an address (`/login?from=/projects/abc`) that says which page to open once the person may be there.
const fromParam = 'from';

/// Where the app opens after signing in: the home page on a computer, the conversations on a phone.
String landingFor({required bool desktop}) => desktop ? Paths.home : Paths.landing;

/// Pages anyone can open, signed in or not, because a mailed link (or Google, sending the web app back) points at them.
const _linkPaths = {Paths.invite, Paths.googleReturn};
const _signedOutPaths = {Paths.login};

/// The one place that decides where the user may be. Returns null to stay, or the location to go to.
///
/// [needsBootstrap] and [onboardingCompleted] are null until the server has answered.
String? redirectFor({
  required SessionState session,
  required bool? needsBootstrap,
  required bool? onboardingCompleted,
  required Uri location,
  bool biometricOffer = false,
  bool desktop = false,
}) {
  // A tapped link arrives whole (`https://<host>/invite?token=...`, `inkmind://app/chats`). From here on only its path
  // counts: the splash and the login page remember where to return by path, and would drop a whole address.
  if (location.hasScheme) return Uri(path: location.path.isEmpty ? '/' : location.path, query: location.hasQuery ? location.query : null).toString();
  final path = location.path;
  if (path == Paths.playground) return null;
  final from = location.queryParameters[fromParam];

  String toSplash() => path == Paths.splash ? '' : _withFrom(Paths.splash, location);
  String landing() => _safeFrom(from) ?? landingFor(desktop: desktop);

  switch (session) {
    case SessionLoading() || SessionUnavailable():
      final target = toSplash();
      return target.isEmpty ? null : target;
    case SignedOut():
      if (needsBootstrap == null) {
        final target = toSplash();
        return target.isEmpty ? null : target;
      }
      // The app was opened on a mailed link: the splash held it while the session loaded, so open it now.
      final remembered = path == Paths.splash ? _safeFrom(from) : null;
      if (remembered != null && _linkPaths.contains(Uri.parse(remembered).path)) return remembered;
      if (_linkPaths.contains(path)) return null;
      if (needsBootstrap) return path == Paths.setup ? null : Paths.setup;
      if (_signedOutPaths.contains(path)) return null;
      if (path == Paths.splash) return remembered == null ? Paths.login : _withFrom(Paths.login, location, keep: remembered);
      if (path == '/' || path == Paths.setup || session.userInitiated) return Paths.login;
      return _withFrom(Paths.login, location, keep: from);
    case SignedIn():
      if (onboardingCompleted == null) {
        final target = toSplash();
        return target.isEmpty ? null : target;
      }
      if (biometricOffer) return path == Paths.biometric ? null : Paths.biometric;
      if (path == Paths.invite) return null;
      if (!onboardingCompleted) return path.startsWith(Paths.onboarding) ? null : Paths.onboarding;
      final authOnly = path == Paths.splash || path == '/' || path == Paths.setup || path.startsWith(Paths.onboarding) || path == Paths.biometric || path == Paths.googleReturn || _signedOutPaths.contains(path);
      if (authOnly) return landing();
      // The home page is for computers; a phone (or a window too narrow for it) goes to the conversations.
      return path == Paths.home && !desktop ? Paths.chats : null;
  }
}

/// Remembers where the user was going so login or startup can return there. Never remembers an auth page.
String _withFrom(String page, Uri location, {String? keep}) {
  final target = keep ?? (location.path == Paths.splash ? location.queryParameters[fromParam] : _safeFrom(location.toString()));
  if (target == null || _safeFrom(target) == null) return page;
  return Uri(path: page, queryParameters: {fromParam: target}).toString();
}

/// Only in-app paths that are not auth pages or the splash are worth returning to.
String? _safeFrom(String? from) {
  if (from == null || !from.startsWith('/') || from.startsWith('//')) return null;
  final path = Uri.parse(from).path;
  const skipped = {'/', Paths.splash, Paths.setup, Paths.login};
  return skipped.contains(path) || path.startsWith(Paths.onboarding) ? null : from;
}
