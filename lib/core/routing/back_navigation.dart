import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What "back" does on a page one level down: pop to the page it was opened from, and when it was opened by address (a link,
/// a reload, the setup checklist) and has nothing under it, go to the page it belongs to, so back never leaves the app.
///
/// The top bar's back button and the system back share this ([AppTopBar.onBack]).
void goBack(BuildContext context, {required String fallback}) => context.canPop() ? context.pop() : context.go(fallback);
