import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:inkmind_ui/theme/app_theme.dart';
import 'package:inkmind_ui/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

import 'export/export_session.dart';
import 'export/export_step.dart';
import 'screens/export_page.dart';

/// The program: one window, one page, in the look of the companion app on a computer.
class ChatExportApp extends StatefulWidget {
  const ChatExportApp({super.key, required this.session});

  final ExportSession session;

  static const name = 'ייצוא שיחות';

  @override
  State<ChatExportApp> createState() => _ChatExportAppState();
}

class _ChatExportAppState extends State<ChatExportApp> {
  late final AppLifecycleListener _window = AppLifecycleListener(onExitRequested: _mayClose);

  /// The window was asked to close in the middle of a copy, and closes when the person says to stop it.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _window;
    widget.session.addListener(_leaveWhenStopped);
  }

  @override
  void dispose() {
    widget.session.removeListener(_leaveWhenStopped);
    _window.dispose();
    super.dispose();
  }

  Future<AppExitResponse> _mayClose() async {
    if (widget.session.step case CopyStep(stopping: false)) {
      _leaving = true;
      widget.session.askToStop();
      return AppExitResponse.cancel;
    }
    await widget.session.close();
    return AppExitResponse.exit;
  }

  Future<void> _leaveWhenStopped() async {
    if (!_leaving) return;
    if (widget.session.step case CopyStep(:final asksToStop, :final stopping)) {
      if (!asksToStop && !stopping) _leaving = false;
      return;
    }
    _leaving = false;
    // The copy ended by itself while the question stood: the person sees how.
    if (widget.session.step is DoneStep || widget.session.step is ProblemStep) return;
    await widget.session.close();
    await ServicesBinding.instance.exitApplication(AppExitType.required);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: ChatExportApp.name,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    locale: const Locale('he'),
    supportedLocales: const [Locale('he')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: DeskScope(
      desk: Desk.page,
      child: ExportPage(session: widget.session),
    ),
  );
}
