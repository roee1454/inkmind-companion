import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform/pwa_install.dart';
import '../../theme/app_theme.dart';
import '../../ui/ui.dart';

/// How long "not now" keeps the offer away.
const pwaSnooze = Duration(days: 7);

/// Wraps the signed-in app: when it runs in a phone browser and is not installed yet, offers once to put it
/// on the home screen (the browser's install dialog, or the Share → Add to Home Screen steps on iOS).
class PwaInstallGate extends ConsumerStatefulWidget {
  const PwaInstallGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PwaInstallGate> createState() => _PwaInstallGateState();
}

class _PwaInstallGateState extends ConsumerState<PwaInstallGate> {
  StreamSubscription<void>? _sub;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    final install = ref.read(pwaInstallProvider);
    _sub = install.changes.listen((_) => _maybeOffer());
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOffer());
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _maybeOffer() async {
    if (!mounted || _shown) return;
    final install = ref.read(pwaInstallProvider);
    final offer = install.offer;
    if (offer == InstallOffer.none) return;
    _shown = true;
    final accepted = await showPwaInstallSheet(context, offer: offer, install: install);
    // Closed any other way ("not now", tapping outside): stay quiet for a while.
    if (accepted != true) install.snooze(pwaSnooze);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The install offer. Resolves to true when the app was installed (or the steps were followed).
Future<bool?> showPwaInstallSheet(BuildContext context, {required InstallOffer offer, required PwaInstall install}) {
  final selected = ValueNotifier<InstallPlatform>(install.platform);
  return showAppSheet<bool>(
    context,
    title: 'להתקין את האפליקציה?',
    subtitle: 'פתיחה מהירה ממסך הבית, במסך מלא וללא סרגל הדפדפן.',
    body: PwaInstallBody(install: install, selected: selected),
    footer: _Actions(install: install, selected: selected),
  ).whenComplete(selected.dispose);
}

/// "Install" only where the browser can do it for us (its own tab); otherwise "got it".
class _Actions extends StatefulWidget {
  const _Actions({required this.install, required this.selected});

  final PwaInstall install;
  final ValueNotifier<InstallPlatform> selected;

  @override
  State<_Actions> createState() => _ActionsState();
}

class _ActionsState extends State<_Actions> {
  bool _busy = false;

  Future<void> _install() async {
    setState(() => _busy = true);
    final ok = await widget.install.install();
    if (mounted) Navigator.of(context).pop(ok);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<InstallPlatform>(
    valueListenable: widget.selected,
    builder: (context, platform, _) {
      final native = widget.install.canPromptNative && platform == widget.install.platform;
      return SheetActions(
        primaryLabel: native ? 'התקנה' : 'הבנתי',
        // Following the steps oneself counts as done and the offer is not repeated.
        onPrimary: _busy ? null : (native ? _install : () => Navigator.of(context).pop(true)),
        secondaryLabel: 'לא עכשיו',
        onSecondary: () => Navigator.of(context).pop(false),
      );
    },
  );
}

/// The logo, a switch between the three platforms (the detected one first) and the steps of the chosen one.
class PwaInstallBody extends StatelessWidget {
  const PwaInstallBody({super.key, required this.install, required this.selected});

  final PwaInstall install;
  final ValueNotifier<InstallPlatform> selected;

  static const _labels = ['iPhone', 'Android', 'מחשב'];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ValueListenableBuilder<InstallPlatform>(
      valueListenable: selected,
      builder: (context, platform, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.bgCanvas, borderRadius: Radii.circular(Radii.lg), border: Border.all(color: c.borderDefault)),
              child: const LogoMark(height: 56),
            ),
          ),
          const SizedBox(height: Space.lg),
          AppSegmentedControl(options: _labels, selectedIndex: platform.index, onChanged: (i) => selected.value = InstallPlatform.values[i]),
          const SizedBox(height: Space.lg),
          ..._content(context, platform),
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context, InstallPlatform platform) {
    final c = context.colors;
    Widget caption(String text) => Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Text(text, style: AppText.labelMedium.copyWith(color: c.textSecondary)),
    );
    Widget note(String text) => Text(text, textAlign: TextAlign.center, style: AppText.caption.copyWith(color: c.textSecondary));
    switch (platform) {
      case InstallPlatform.ios:
        return [
          const _Step(number: 1, icon: Icons.ios_share_rounded, text: 'לחצו על כפתור השיתוף בשורת הכלים של Safari'),
          const _Step(number: 2, icon: Icons.add_box_outlined, text: 'גללו ובחרו ״הוספה למסך הבית״'),
          const _Step(number: 3, icon: Icons.check_circle_outline_rounded, text: 'אשרו ב״הוספה״ והאפליקציה תופיע במסך הבית'),
          note('פתחו את האתר ב-Safari (בדפדפנים אחרים ההוספה למסך הבית עשויה לא להיות זמינה)'),
        ];
      case InstallPlatform.android:
        return [
          if (install.canPromptNative && install.platform == InstallPlatform.android) ...[
            Text('לחצו על ״התקנה״ והדפדפן יוסיף את האפליקציה למסך הבית', textAlign: TextAlign.center, style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
            const SizedBox(height: Space.md),
            caption('או ידנית:'),
          ],
          const _Step(number: 1, icon: Icons.more_vert_rounded, text: 'פתחו את תפריט שלוש הנקודות (⋮) בפינה העליונה של Chrome'),
          const _Step(number: 2, icon: Icons.install_mobile_rounded, text: 'בחרו ״התקנת אפליקציה״ (או ״הוספה למסך הבית״)'),
          const _Step(number: 3, icon: Icons.check_circle_outline_rounded, text: 'אשרו ב״התקנה״'),
        ];
      case InstallPlatform.desktop:
        final chromium = [
          caption('Chrome / Edge'),
          const _Step(number: 1, icon: Icons.install_desktop_rounded, text: 'חפשו את סמל ההתקנה (מסך עם חץ למטה) בקצה שורת הכתובת ולחצו עליו'),
          const _Step(number: 2, icon: Icons.more_vert_rounded, text: 'או בתפריט ⋮ ← ״שמירה ושיתוף״ ← ״התקנת האתר כאפליקציה״ (ב-Edge: תפריט … ← ״אפליקציות״ ← ״התקנת אתר זה כאפליקציה״)'),
          const _Step(number: 3, icon: Icons.check_circle_outline_rounded, text: 'אשרו ב״התקנה״'),
        ];
        final safari = [
          caption('Safari ב-Mac'),
          const _Step(number: 1, icon: Icons.ios_share_rounded, text: 'בתפריט קובץ (File) או בכפתור השיתוף בחרו ״הוספה ל-Dock״'),
          const _Step(number: 2, icon: Icons.check_circle_outline_rounded, text: 'אשרו ב״הוספה״'),
        ];
        return install.browser == InstallBrowser.safari ? [...safari, ...chromium] : [...chromium, ...safari];
    }
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.icon, required this.text});

  final int number;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Container(
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(color: c.bgCanvas, borderRadius: Radii.circular(Radii.md), border: Border.all(color: c.borderDefault)),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
              child: Icon(icon, color: c.textBrand),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Text('$number. $text', style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }
}
