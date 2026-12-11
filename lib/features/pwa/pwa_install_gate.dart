import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform/pwa_install.dart';
import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../../ui/brand/logo_mark.dart';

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

/// The install offer. Resolves to true when the app was installed (or the iOS steps were followed).
Future<bool?> showPwaInstallSheet(BuildContext context, {required InstallOffer offer, required PwaInstall install}) =>
    showAppSheet<bool>(
      context,
      title: 'להתקין את האפליקציה?',
      subtitle: 'פתיחה מהירה ממסך הבית, במסך מלא וללא סרגל הדפדפן.',
      body: PwaInstallBody(offer: offer),
      footer: _Actions(offer: offer, install: install),
    );

class _Actions extends StatefulWidget {
  const _Actions({required this.offer, required this.install});

  final InstallOffer offer;
  final PwaInstall install;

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
  Widget build(BuildContext context) {
    final native = widget.offer == InstallOffer.native;
    return SheetActions(
      primaryLabel: native ? 'התקנה' : 'הבנתי',
      // On iOS the user follows the steps themselves: "got it" counts as done and the offer is not repeated.
      onPrimary: _busy ? null : (native ? _install : () => Navigator.of(context).pop(true)),
      secondaryLabel: 'לא עכשיו',
      onSecondary: () => Navigator.of(context).pop(false),
    );
  }
}

/// The picture and, on iOS, the three steps.
class PwaInstallBody extends StatelessWidget {
  const PwaInstallBody({super.key, required this.offer});

  final InstallOffer offer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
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
        if (offer == InstallOffer.iosSteps) ...[
          const _Step(number: 1, icon: Icons.ios_share_rounded, text: 'לחצו על כפתור השיתוף בשורת הכלים של Safari'),
          const _Step(number: 2, icon: Icons.add_box_outlined, text: 'גללו ובחרו ״הוספה למסך הבית״'),
          const _Step(number: 3, icon: Icons.check_circle_outline_rounded, text: 'אשרו ב״הוספה״ והאפליקציה תופיע במסך הבית'),
          const SizedBox(height: Space.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.arrow_downward_rounded, size: 18, color: c.textSecondary),
              const SizedBox(width: Space.xs),
              Text('כפתור השיתוף נמצא בתחתית המסך', style: AppText.caption.copyWith(color: c.textSecondary)),
            ],
          ),
        ] else
          Text('בלחיצה על "התקנה" הדפדפן יוסיף את האפליקציה למסך הבית.', textAlign: TextAlign.center, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
      ],
    );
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
