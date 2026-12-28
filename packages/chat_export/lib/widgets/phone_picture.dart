import 'dart:math' as math;

import 'package:inkmind_ui/theme/app_theme.dart';
import 'package:inkmind_ui/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

/// What the iPhone in the person's hand looks like, or should look like, right now.
enum PhoneScene {
  /// The cable is out, and moves to where it goes.
  unplugged,
  several,
  trust,
  locked,
  passcode,
  reading,

  /// Plugged in, and nothing is asked of it: the computer is what has to be seen to.
  idle,
  connected,
  refused,

  /// The chats go over, and fill as they do.
  copying,

  /// Everything is here and the cable can be pulled out.
  copied;

  bool get plugged => this != unplugged && this != copied;
}

/// A drawn iPhone and its cable, on the side of the card. It shows the state the words are about: the question to answer, the
/// lock to open, how many of the chats are here.
class PhonePicture extends StatelessWidget {
  const PhonePicture(this.scene, {super.key, this.progress = 0, this.plugged});

  final PhoneScene scene;

  /// Whether the cable is in, where it is not what the scene says.
  final bool? plugged;

  /// 0 to 1, for [PhoneScene.copying].
  final double progress;

  static const Size _phone = Size(212, 424);

  /// Room under the phone for the plug, out and in.
  static const double _under = 110;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.xxl, Space.xl, 0),
      child: FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 36,
          children: [for (var i = 0; i < (scene == PhoneScene.several ? 2 : 1); i++) _phoneOnCable(context)],
        ),
      ),
    ),
  );

  Widget _phoneOnCable(BuildContext context) => SizedBox(
    width: _phone.width,
    height: _phone.height + _under,
    child: Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned.fill(
          child: _Cable(plugged: plugged ?? scene.plugged, invites: scene == PhoneScene.unplugged, top: _phone.height),
        ),
        _Phone(size: _phone, child: _screen(context)),
      ],
    ),
  );

  Widget _screen(BuildContext context) {
    final c = context.colors;
    return switch (scene) {
      PhoneScene.unplugged || PhoneScene.several || PhoneScene.idle => const _Clock(),
      PhoneScene.trust => const Center(child: _Question()),
      PhoneScene.locked => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppGlyphIcon(AppIcons.lock, size: 56, color: c.textBrand),
          const SizedBox(height: 120),
          Container(
            width: 84,
            height: 5,
            decoration: BoxDecoration(color: c.textBrand, borderRadius: Radii.circular(3)),
          ),
        ],
      ),
      PhoneScene.passcode => const Center(child: _Keys()),
      PhoneScene.reading => const Center(child: AppSpinner(size: SpinnerSize.medium)),
      PhoneScene.connected || PhoneScene.copied => const Center(child: InkCheck(size: 72)),
      PhoneScene.refused => Center(child: AppGlyphIcon(AppIcons.alertCircle, size: 64, color: c.textDanger)),
      PhoneScene.copying => _Chats(progress: progress),
    };
  }
}

class _Phone extends StatelessWidget {
  const _Phone({required this.size, required this.child});

  final Size size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size.width,
      height: size.height,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(40),
        border: Border.all(color: c.textBrand, width: 4),
      ),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 17,
            decoration: BoxDecoration(color: c.textBrand, borderRadius: Radii.circular(9)),
          ),
          Expanded(
            child: SizedBox(width: double.infinity, child: child),
          ),
        ],
      ),
    );
  }
}

/// The time on a phone that lies there.
class _Clock extends StatelessWidget {
  const _Clock();

  @override
  Widget build(BuildContext context) => Align(
    alignment: const Alignment(0, -0.72),
    child: Text('9:41', style: AppText.displayLarge.copyWith(fontSize: 52, height: 1.1, color: context.colors.textBrand)),
  );
}

/// The question an iPhone asks the first time, with the answer to press filled in.
class _Question extends StatelessWidget {
  const _Question();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget answer(String words, {required bool press}) => Container(
      width: double.infinity,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: press ? c.actionPrimary : null, borderRadius: Radii.circular(19)),
      child: Text(words, style: AppText.labelMedium.copyWith(color: press ? c.textOnPrimary : c.textSecondary)),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(22)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'לתת אמון במחשב הזה?',
            textAlign: TextAlign.center,
            style: AppText.labelLarge.copyWith(color: c.textBrand),
          ),
          const SizedBox(height: Space.md),
          answer('כן, לתת אמון', press: true),
          answer('לא', press: false),
        ],
      ),
    );
  }
}

/// The keys an iPhone shows for its passcode.
class _Keys extends StatelessWidget {
  const _Keys();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget dot(int i) => Container(
      width: 11,
      height: 11,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: i < 2 ? c.textBrand : null,
        border: Border.all(color: c.textBrand, width: 1.6),
      ),
    );
    Widget key(String digit) => Container(
      width: 42,
      height: 42,
      margin: const EdgeInsets.all(5),
      alignment: Alignment.center,
      decoration: digit.isEmpty ? null : BoxDecoration(shape: BoxShape.circle, color: c.bgSubtle),
      child: Text(digit, style: AppText.titleSmall.copyWith(color: c.textBrand)),
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < 6; i++) dot(i)]),
          const SizedBox(height: Space.lg),
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            ['', '0', ''],
          ])
            Row(mainAxisSize: MainAxisSize.min, children: [for (final digit in row) key(digit)]),
        ],
      ),
    );
  }
}

/// A chat whose bubbles fill in from the top as the copy goes on.
class _Chats extends StatelessWidget {
  const _Chats({required this.progress});

  final double progress;

  /// How wide each bubble is, and whether the studio wrote it.
  static const _bubbles = [
    (0.62, false),
    (0.48, true),
    (0.74, true),
    (0.55, false),
    (0.7, true),
    (0.4, false),
    (0.66, false),
    (0.52, true),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final (i, (width, ours)) in _bubbles.indexed)
          Align(
            alignment: ours ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
            child: FractionallySizedBox(
              widthFactor: width,
              child: ClipRRect(
                borderRadius: Radii.circular(13),
                child: SizedBox(
                  height: 30,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(color: c.bgSubtle),
                      AnimatedFractionallySizedBox(
                        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        alignment: ours ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                        widthFactor: (progress * _bubbles.length - i).clamp(0, 1),
                        child: ColoredBox(color: ours ? c.actionPrimary : c.actionSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The cable that comes up from the computer. While a phone is awaited its plug goes up to where it belongs, and again.
class _Cable extends StatefulWidget {
  const _Cable({required this.plugged, required this.invites, required this.top});

  final bool plugged;
  final bool invites;

  /// Where the phone ends.
  final double top;

  @override
  State<_Cable> createState() => _CableState();
}

class _CableState extends State<_Cable> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _play();
  }

  @override
  void didUpdateWidget(_Cable old) {
    super.didUpdateWidget(old);
    _play();
  }

  void _play() {
    if (widget.invites && !MediaQuery.disableAnimationsOf(context)) {
      if (!_clock.isAnimating) _clock.repeat();
    } else {
      _clock.stop();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  /// Up in the first half, a rest, and down again.
  double _in(double t) => switch (t) {
    < 0.35 => Curves.easeInOutCubic.transform(t / 0.35),
    < 0.7 => 1,
    _ => 1 - Curves.easeInOutCubic.transform((t - 0.7) / 0.3),
  };

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _clock,
    builder: (context, _) => CustomPaint(
      painter: _CablePainter(
        color: context.colors.textBrand,
        top: widget.top,
        gap: widget.plugged ? 0 : 34 * (1 - (_clock.isAnimating ? _in(_clock.value) * 0.8 : 0)),
      ),
    ),
  );
}

class _CablePainter extends CustomPainter {
  const _CablePainter({required this.color, required this.top, required this.gap});

  final Color color;
  final double top;

  /// Between the phone and the plug.
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2, y = top + gap;
    final fill = Paint()..color = color;
    if (gap > 0) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 9, y - 9, 18, 12), const Radius.circular(3)), fill);
    }
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 15, y, 30, 34), const Radius.circular(8)), fill);
    final below = math.max(size.height, y + 34);
    canvas.drawLine(
      Offset(x, y + 30),
      Offset(x, below + 40),
      Paint()
        ..color = color
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CablePainter old) => old.gap != gap || old.color != color || old.top != top;
}
