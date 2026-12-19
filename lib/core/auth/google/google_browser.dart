import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:url_launcher/url_launcher.dart';

/// The scheme the server sends the phone apps back on (`inkmind-auth://google?code=...`).
const googleCallbackScheme = 'inkmind-auth';

/// Opens Google's consent page. On a phone it is the system browser sheet (SFSafariViewController's sibling
/// ASWebAuthenticationSession on iOS, a Custom Tab on Android), which closes itself on the `inkmind-auth` link and
/// returns it. On the web the page itself goes to Google and comes back to `/auth/google`, so this never returns.
abstract class GoogleBrowser {
  Future<Uri> open(Uri url);
}

class SystemGoogleBrowser implements GoogleBrowser {
  @override
  Future<Uri> open(Uri url) async {
    if (kIsWeb) {
      await launchUrl(url, webOnlyWindowName: '_self');
      // The page is leaving; nothing after this runs.
      return Future<Uri>.delayed(const Duration(days: 1), () => throw StateError('page did not leave'));
    }
    final result = await FlutterWebAuth2.authenticate(
      url: url.toString(),
      callbackUrlScheme: googleCallbackScheme,
      options: const FlutterWebAuth2Options(preferEphemeral: false),
    );
    return Uri.parse(result);
  }
}

/// The mock API has no Google: the "consent" comes back at once with a code the mock accepts.
class MockGoogleBrowser implements GoogleBrowser {
  @override
  Future<Uri> open(Uri url) async => Uri.parse('$googleCallbackScheme://google?code=mock-google-code-0000');
}
