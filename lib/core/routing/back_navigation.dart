import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart' show Breakpoints;
import '../../features/shell/destinations.dart' show destinationFor;
import 'route_guard.dart' show Paths;

/// What "back" does on a page one level down: pop to the page it was opened from, and when it was opened by address (a link,
/// a reload, the setup checklist) and has nothing under it, go to the page it belongs to, so back never leaves the app.
///
/// The top bar's back button and the system back share this ([AppTopBar.onBack]).
void goBack(BuildContext context, {required String fallback}) => context.canPop() ? context.pop() : context.go(fallback);

/// The back action of a page that is a destination of the navigation, taken from [destinations] so nothing is listed twice.
///
/// A tab of the bottom bar is a root: it never has a back arrow, with or without the bar showing. A page listed under "More"
/// stands alone on a phone, without the bottom bar, so it carries a back arrow (to the page it was opened from, else home).
/// From 1024 px wide the side navigation stays and there is no arrow. A new destination gets the right behaviour from its
/// `tab` flag alone.
VoidCallback? moreBack(BuildContext context) {
  if (MediaQuery.sizeOf(context).width >= Breakpoints.desktop) return null;
  // Without a router above (a page shown on its own, in a test) the page is taken to be one under "More".
  final router = GoRouter.maybeOf(context);
  final root = router == null ? null : destinationFor(router.routerDelegate.currentConfiguration.uri.path);
  if (root != null && root.tab) return null;
  return () => goBack(context, fallback: Paths.landing);
}
