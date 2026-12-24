import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/state/last_member.dart';
import '../features/shell/widgets/desktop_frame.dart';
import '../theme/app_theme.dart';
import 'app_router.dart';
import 'display_look.dart';
import 'live_sync.dart';
import 'launch_loader.dart';
import 'opening_animation.dart';
import 'push_bridge.dart';
import 'sign_in_pour.dart';
import 'theme_mode.dart';

class InkmindApp extends ConsumerWidget {
  const InkmindApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(liveSyncProvider);
    ref.watch(lastMemberProvider);
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ref.watch(themeModeProvider),
      builder: (context, mode, _) => MaterialApp.router(
        title: 'Inkmind',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        // The studio app is Hebrew only; every screen is right to left.
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: ref.watch(routerProvider),
        builder: (context, child) => ValueListenableBuilder<DisplayLook>(
          valueListenable: ref.watch(displayLookProvider),
          builder: (context, look, app) => DisplayScope(look: look, child: app!),
          child: Theme(
            data: AppMotion.isWide(context) ? Theme.of(context) : AppTheme.phone(Theme.of(context).brightness),
            child: OpeningAnimation(
              child: LaunchLoader(
                child: SignInPour(
                  child: PushBridge(
                    child: DesktopFrame(child: child ?? const SizedBox.shrink()),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
