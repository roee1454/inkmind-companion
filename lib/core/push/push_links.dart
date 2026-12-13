import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The route (in the server's words, `/conversations/ID`) a tapped notification wants to open, until the app has gone
/// there. Kept while signed out, so a tap on a closed app lands on the page after sign-in.
class PendingPushLink extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String link) => state = link;

  void clear() => state = null;
}

final pendingPushLinkProvider = NotifierProvider<PendingPushLink, String?>(PendingPushLink.new);
