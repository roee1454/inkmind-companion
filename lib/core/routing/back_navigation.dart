import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart' show Breakpoints;
import 'route_guard.dart' show Paths;

/// What "back" does on a page one level down: pop to the page it was opened from, and when it was opened by address (a link,
/// a reload, the setup checklist) and has nothing under it, go to the page it belongs to, so back never leaves the app.
///
/// The top bar's back button and the system back share this ([AppTopBar.onBack]).
void goBack(BuildContext context, {required String fallback}) => context.canPop() ? context.pop() : context.go(fallback);

/// The back action of a page listed under "More": on a phone these pages stand alone, without the bottom bar, so they carry
/// a back arrow (to the page they were opened from, else home). From 1024 px wide the side navigation stays and there is no arrow.
VoidCallback? moreBack(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= Breakpoints.desktop ? null : () => goBack(context, fallback: Paths.landing);
