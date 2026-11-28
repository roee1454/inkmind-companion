import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a page outside the app (Google's consent page). A seam so tests do not launch anything.
abstract interface class UrlOpener {
  /// True when the page was opened.
  Future<bool> open(Uri url);
}

class SystemUrlOpener implements UrlOpener {
  const SystemUrlOpener();

  @override
  Future<bool> open(Uri url) => launchUrl(url, mode: LaunchMode.externalApplication);
}

final urlOpenerProvider = Provider<UrlOpener>((ref) => const SystemUrlOpener());
