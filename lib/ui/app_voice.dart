import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_bubble.dart';
import 'app_desk.dart';
import 'app_feedback.dart';
import 'app_icons.dart';
import 'app_media.dart' show BubbleMeta;
import 'app_message_mark.dart';
import 'app_message_touch.dart';
import 'app_messaging.dart';
import 'motion/ink_live.dart';
import 'motion/ink_soft.dart' show inkFlows;
import 'motion/ink_squiggle.dart';
import 'motion/message_ink.dart';
import 'motion/message_room.dart';
import 'pressable.dart';
import 'app_glyph.dart';

// ── Voice notes: the player bubble, and recording in the composer ──

/// Bars in a voice note's waveform; the server draws the same number for notes that arrive on WhatsApp.
const voiceWaveformBars = 40;

/// What a recorder hands back: the file as the phone or browser made it. The server turns it into a WhatsApp voice note.
class RecordedAudio {
  const RecordedAudio({
    required this.bytes,
    required this.mimeType,
    required this.filename,
  });
  final List<int> bytes;
  final String mimeType;
  final String filename;
}

/// A finished recording, ready to send: the file, how long it is and its waveform (from the levels heard while recording).
class VoiceClip {
  const VoiceClip({
    required this.audio,
    required this.duration,
    required this.waveform,
  });
  final RecordedAudio audio;
  final Duration duration;
  final List<int> waveform;
}

/// The microphone, behind an interface so the design system does not depend on a recording plugin (and the playground
/// can fake it).
abstract class VoiceCapture {
  /// Starts recording. False when the microphone is not allowed or not there.
  Future<bool> start();

  /// Loudness while recording, 0 (silence) to 1, several times a second.
  Stream<double> get levels;

  /// Ends the recording and returns its file; null when nothing was recorded.
  Future<RecordedAudio?> stop();

  /// Ends the recording and throws it away.
  Future<void> cancel();
}

/// "0:07", "12:40".
String formatVoiceDuration(Duration d) {
  final s = d.inSeconds;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// Squeezes the levels heard while recording into [bars] bar heights from 0 to 100, the loudest at 100.
List<int> waveformFromLevels(
  List<double> levels, {
  int bars = voiceWaveformBars,
}) {
  if (levels.isEmpty) return List.filled(bars, 0);
  final out = <double>[];
  for (var i = 0; i < bars; i++) {
    final from = (i * levels.length) ~/ bars;
    final to = math.max(from + 1, ((i + 1) * levels.length) ~/ bars);
    var peak = 0.0;
    for (var j = from; j < to && j < levels.length; j++) {
      peak = math.max(peak, levels[j]);
    }
    out.add(peak);
  }
  final loudest = out.reduce(math.max);
  return [for (final v in out) loudest == 0 ? 0 : (v / loudest * 100).round()];
}

/// The bars of a voice note, filled up to [progress]. Time runs left to right in Hebrew too, as on every media player
/// (Material and Apple keep playback controls and timelines unmirrored). Tapping or dragging seeks, when [onSeek] is
/// given; the knob shows only while the note is the one playing or paused part-way.
///
/// In the looks where ink moves each bar fills from its foot when its moment comes, those around it swell, and there is no
/// knob; the bars of a note that just arrived rise one after the other.
class VoiceWaveform extends StatefulWidget {
  const VoiceWaveform({
    super.key,
    required this.waveform,
    required this.progress,
    required this.played,
    required this.unplayed,
    this.knob,
    this.playing = false,
    this.onSeek,
    this.height = 28,
  });

  final List<int> waveform;
  final double progress;
  final Color played;
  final Color unplayed;

  /// The knob's colour; null hides it.
  final Color? knob;
  final bool playing;
  final ValueChanged<double>? onSeek;
  final double height;

  @override
  State<VoiceWaveform> createState() => _VoiceWaveformState();
}

class _VoiceWaveformState extends State<VoiceWaveform> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  final _swell = InkSpring(0, stiffness: 320, damping: 0.5);

  /// How far the bars have risen.
  double _up = 1;
  bool _begun = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final flows = inkFlows(context), arrival = MessageArrival.of(context);
    if (!_begun && flows && arrival != null) {
      // After the bubble itself.
      _up = -0.22 - arrival.after / 0.55;
      _clock.wake();
    }
    _begun = true;
    if (!flows) _up = 1;
    _follow();
  }

  @override
  void didUpdateWidget(VoiceWaveform old) {
    super.didUpdateWidget(old);
    if (old.playing != widget.playing) _follow();
  }

  void _follow() {
    final to = widget.playing && inkFlows(context) ? 1.0 : 0.0;
    if (_swell.to == to) return;
    _swell.to = to;
    _clock.wake();
  }

  bool _step(double dt) {
    _up = math.min(1, _up + dt / 0.55);
    _swell.step(dt);
    if (_up < 1 || !_swell.still) return true;
    _swell.jump(_swell.to);
    return false;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final flows = inkFlows(context), seek = widget.onSeek;
    return LayoutBuilder(
      builder: (context, box) {
        double fraction(Offset local) => (local.dx / box.maxWidth).clamp(0.0, 1.0);

        final paint = CustomPaint(
          size: Size(box.maxWidth, widget.height),
          painter: _WaveformPainter(
            this,
            bars: widget.waveform.isEmpty ? List.filled(voiceWaveformBars, 0) : widget.waveform,
            progress: widget.progress.clamp(0.0, 1.0),
            played: widget.played,
            unplayed: widget.unplayed,
            knob: flows ? null : widget.knob,
            flows: flows,
          ),
        );
        if (seek == null) return paint;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => seek(fraction(d.localPosition)),
          onHorizontalDragUpdate: (d) => seek(fraction(d.localPosition)),
          child: paint,
        );
      },
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter(
    this.state, {
    required this.bars,
    required this.progress,
    required this.played,
    required this.unplayed,
    required this.knob,
    required this.flows,
  }) : super(repaint: state._clock);

  final _VoiceWaveformState state;
  final List<int> bars;
  final double progress;
  final Color played;
  final Color unplayed;
  final Color? knob;
  final bool flows;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / bars.length;
    final width = math.max(2.0, slot * 0.58);
    final paint = Paint(), up = math.max(0.0, state._up);
    for (var i = 0; i < bars.length; i++) {
      final away = i + 0.5 - progress * bars.length;
      final risen = up == 1 ? 1.0 : inkEaseOut((up * 1.8 - i / bars.length * 0.8).clamp(0.0, 1.0));
      final swollen = 1 + 0.38 * state._swell.x * math.exp(-away * away / 3.2);
      // A quiet bar still shows, so silence reads as a line and not as nothing.
      final h = math.max(width, size.height * (bars[i].clamp(0, 100) / 100)) * risen * swollen;
      final bar = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(slot * i + slot / 2, size.height / 2), width: width, height: h),
        Radius.circular(width / 2),
      );
      final full = flows ? (progress * bars.length - i).clamp(0.0, 1.0) : (away <= 0 ? 1.0 : 0.0);
      if (full < 1) canvas.drawRRect(bar, paint..color = unplayed);
      if (full <= 0) continue;
      if (full < 1) {
        canvas
          ..save()
          ..clipRect(Rect.fromLTRB(bar.left, bar.bottom - h * full, bar.right, bar.bottom));
      }
      canvas.drawRRect(bar, paint..color = played);
      if (full < 1) canvas.restore();
    }
    if (knob != null) {
      final x = size.width * progress;
      canvas.drawCircle(
        Offset(x.clamp(5, size.width - 5), size.height / 2),
        6,
        Paint()..color = knob!,
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) =>
      old.progress != progress ||
      old.bars != bars ||
      old.played != played ||
      old.unplayed != unplayed ||
      old.knob != knob ||
      old.flows != flows;
}

/// A voice note in the conversation: play or pause, the waveform (tap or drag to jump), its length or where playback is,
/// and the speed while it plays. Same sides and colours as [MessageBubble]; the transcript is never shown.
class VoiceNoteBubble extends StatelessWidget {
  const VoiceNoteBubble({
    super.key,
    required this.sender,
    required this.time,
    required this.duration,
    required this.waveform,
    this.position = Duration.zero,
    this.active = false,
    this.playing = false,
    this.loading = false,
    this.speed = 1,
    this.onTogglePlay,
    this.onSeek,
    this.onSpeed,
    this.status,
    this.senderLabel,
  });

  final MessageSender sender;
  final String time;

  /// Null until it is known (the server is still making the player's copy).
  final Duration? duration;
  final List<int> waveform;
  final Duration position;

  /// This note is the one playing or paused part-way.
  final bool active;
  final bool playing;
  final bool loading;
  final double speed;

  /// Null while the note cannot play yet (a send on its way).
  final VoidCallback? onTogglePlay;
  final ValueChanged<double>? onSeek;
  final VoidCallback? onSpeed;
  final DeliveryStatus? status;
  final String? senderLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final staff = sender == MessageSender.staff;
    final meta = BubbleTones.of(context, sender).quiet;
    final played = staff ? c.textOnPrimary : c.textBrand;
    final unplayed = staff
        ? c.textOnPrimary.withValues(alpha: 0.36)
        : c.borderStrong;
    final total = duration;
    final progress = active && total != null && total.inMilliseconds > 0
        ? position.inMilliseconds / total.inMilliseconds
        : 0.0;
    final shown = active ? position : (total ?? Duration.zero);
    final numbers = AppText.caption.copyWith(
      color: meta,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final length = total == null && !active ? '–:––' : formatVoiceDuration(shown);

    if (context.onDesk) {
      return DeskBubble.media(
        sender: sender,
        time: time,
        senderLabel: senderLabel,
        status: status,
        width: 288,
        // A timeline, so left to right like every player (see [VoiceWaveform]).
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            spacing: 10,
            children: [
              _PlayButton(
                playing: playing,
                loading: loading,
                onTap: onTogglePlay,
                fill: staff ? c.textOnPrimary.withValues(alpha: 0.18) : c.bgSurface,
                glyph: staff ? c.textOnPrimary : c.textBrand,
              ),
              Expanded(
                child: VoiceWaveform(
                  waveform: waveform,
                  progress: progress,
                  played: played,
                  unplayed: unplayed,
                  knob: active ? played : null,
                  playing: playing,
                  onSeek: onTogglePlay == null ? null : onSeek,
                ),
              ),
              Text(length, style: numbers),
              if (active && onSpeed != null) _SpeedChip(speed: speed, onTap: onSpeed!, staff: staff) else const SizedBox(width: Space.xs),
            ],
          ),
        ),
      );
    }

    return BubbleSide(
      sender: sender,
      child: BubbleFill(
        sender: sender,
        status: status,
        child: Container(
          width: 264,
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 8) + BubbleTones.outline(sender),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (senderLabel != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4, bottom: 4),
                  child: Text(
                    senderLabel!,
                    style: AppText.caption.copyWith(
                      color: meta,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              // A timeline, so left to right like every player (see [VoiceWaveform]); only the sender label reads Hebrew.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    _PlayButton(
                      playing: playing,
                      loading: loading,
                      onTap: onTogglePlay,
                      fill: staff ? c.textOnPrimary : c.actionPrimary,
                      glyph: staff ? c.actionPrimary : c.textOnPrimary,
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 6),
                          VoiceWaveform(
                            waveform: waveform,
                            progress: progress,
                            played: played,
                            unplayed: unplayed,
                            knob: active ? played : null,
                    playing: playing,
                            onSeek: onTogglePlay == null ? null : onSeek,
                          ),
                          const SizedBox(height: Space.xs),
                          Row(
                            children: [
                              Text(
                                length,
                                style: numbers,
                              ),
                              if (active && onSpeed != null) ...[
                                const SizedBox(width: Space.sm),
                                _SpeedChip(
                                  speed: speed,
                                  onTap: onSpeed!,
                                  staff: staff,
                                ),
                              ],
                              const Spacer(),
                              BubbleMeta(time: time, sender: sender, status: status),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.playing,
    required this.loading,
    required this.onTap,
    required this.fill,
    required this.glyph,
  });
  final bool playing;
  final bool loading;
  final VoidCallback? onTap;
  final Color fill;
  final Color glyph;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.full,
      semanticLabel: playing ? 'השהיית ההקלטה' : 'השמעת ההקלטה',
      builder: (_, pressed) => AnimatedScale(
        scale: pressed ? 0.92 : 1,
        duration: const Duration(milliseconds: 120),
        curve: AppMotion.curve,
        child: Container(
          width: Sizes.controlSm + 4,
          height: Sizes.controlSm + 4,
          decoration: BoxDecoration(
            color: onTap == null ? fill.withValues(alpha: 0.4) : fill,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: loading
              ? InkSquiggle(width: 24, strokeWidth: 2, color: glyph, plateColor: glyph.withValues(alpha: 0.3))
              : AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  transitionBuilder: (child, a) =>
                      ScaleTransition(scale: a, child: child),
                  child: AppGlyphIcon(
                    playing ? AppIcons.pause : AppIcons.play,
                    key: ValueKey(playing),
                    color: glyph,
                    size: 26,
                  ),
                ),
        ),
      ),
    );
  }
}

class _SpeedChip extends StatelessWidget {
  const _SpeedChip({
    required this.speed,
    required this.onTap,
    required this.staff,
  });
  final double speed;
  final VoidCallback onTap;
  final bool staff;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final label = '${speed == speed.roundToDouble() ? speed.toInt() : speed}×';
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.full,
      semanticLabel: 'מהירות השמעה $label',
      builder: (_, pressed) => Container(
        // A small chip; the tap area around it is the row's height.
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        decoration: BoxDecoration(
          color: staff
              ? c.textOnPrimary.withValues(alpha: pressed ? 0.32 : 0.2)
              : (pressed ? c.borderStrong : context.onDesk ? c.bgSurface : c.bgSubtle),
          borderRadius: Radii.circular(Radii.full),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            label,
            style: AppText.labelSmall.copyWith(
              color: staff ? c.textOnPrimary : c.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Recording ──

enum VoiceRecordPhase { idle, holding, locked }

/// Hold-to-record, as on WhatsApp: press the mic to record, slide toward the reading side to throw it away, slide up to
/// lock it and let go, release to send. A press too short to be a recording shows how it works instead.
class VoiceRecordController extends ChangeNotifier {
  VoiceRecordController({
    required this.capture,
    required this.onClip,
    required this.onMessage,
  });

  /// Said when the microphone may not be used.
  static const noMicrophone = 'אין גישה למיקרופון. אפשר לאשר אותה בהגדרות הטלפון.';

  final VoiceCapture capture;
  final ValueChanged<VoiceClip> onClip;

  /// Tells the person something (no microphone, too short): the composer shows it as a toast.
  final ValueChanged<String> onMessage;

  /// Past this toward the reading side, the recording is thrown away.
  static const cancelDistance = 110.0;

  /// Past this upward, the recording locks and keeps going without a finger.
  static const lockDistance = 72.0;

  /// Shorter than this is a tap, not a recording.
  static const minimum = Duration(milliseconds: 700);

  /// A longer note is sent as it is. WhatsApp shows a play button up to about two and a half minutes; longer notes still
  /// arrive, as a download.
  static const maximum = Duration(minutes: 5);

  VoiceRecordPhase phase = VoiceRecordPhase.idle;
  Duration elapsed = Duration.zero;

  /// How far the finger moved toward cancelling (0..1) and toward the lock (0..1).
  double slide = 0;
  double lift = 0;

  /// Every level heard so far, for the waveform; the newest last.
  final List<double> levels = [];

  Offset? _origin;
  Future<bool>? _starting;
  Stopwatch? _watch;
  Timer? _tick;
  StreamSubscription<double>? _levels;
  bool _ending = false;

  bool get recording => phase != VoiceRecordPhase.idle;

  void press(Offset at) {
    if (recording || _ending) return;
    _origin = at;
    phase = VoiceRecordPhase.holding;
    elapsed = Duration.zero;
    slide = 0;
    lift = 0;
    levels.clear();
    HapticFeedback.mediumImpact();
    notifyListeners();
    _starting = _start();
  }

  Future<bool> _start() async {
    final ok = await capture.start().catchError((Object _) => false);
    if (!ok) {
      _reset();
      onMessage(noMicrophone);
      return false;
    }
    if (!recording) {
      // Released before the microphone was ready.
      await capture.cancel();
      return false;
    }
    _watch = Stopwatch()..start();
    _levels = capture.levels.listen((l) {
      levels.add(l.clamp(0.0, 1.0));
      notifyListeners();
    });
    _tick = Timer.periodic(const Duration(milliseconds: 100), (_) {
      elapsed = _watch?.elapsed ?? Duration.zero;
      if (elapsed >= maximum) unawaited(send());
      notifyListeners();
    });
    return true;
  }

  void move(Offset at, {required bool rtl}) {
    if (phase != VoiceRecordPhase.holding || _origin == null) return;
    final d = at - _origin!;
    // The reading side is the right in Hebrew: a slide that way cancels.
    final toward = math.max(0.0, rtl ? d.dx : -d.dx);
    final up = math.max(0.0, -d.dy);
    slide = (toward / cancelDistance).clamp(0.0, 1.0);
    lift = (up / lockDistance).clamp(0.0, 1.0);
    if (slide >= 1) {
      unawaited(cancel());
    } else if (lift >= 1) {
      phase = VoiceRecordPhase.locked;
      slide = 0;
      HapticFeedback.lightImpact();
    }
    notifyListeners();
  }

  /// The finger left the mic: a held recording is sent (or, when too short, dropped with a hint); a locked one goes on.
  void release() {
    if (phase != VoiceRecordPhase.holding) return;
    final held = _watch?.elapsed ?? Duration.zero;
    if (held < minimum) {
      unawaited(cancel(quiet: true));
      onMessage('החזיקו את המיקרופון כדי להקליט, ושחררו כדי לשלוח');
      return;
    }
    unawaited(send());
  }

  Future<void> send() async {
    if (!recording || _ending) return;
    _ending = true;
    try {
      final started = await (_starting ?? Future.value(false));
      final duration = _watch?.elapsed ?? elapsed;
      final heard = List<double>.of(levels);
      _reset();
      if (!started) return;
      final audio = await capture.stop();
      if (audio == null || audio.bytes.isEmpty) {
        onMessage('ההקלטה לא נשמרה. נסו שוב.');
        return;
      }
      HapticFeedback.selectionClick();
      onClip(
        VoiceClip(
          audio: audio,
          duration: duration,
          waveform: waveformFromLevels(heard),
        ),
      );
    } finally {
      _ending = false;
    }
  }

  Future<void> cancel({bool quiet = false}) async {
    if (!recording || _ending) return;
    _ending = true;
    try {
      final started = await (_starting ?? Future.value(false));
      _reset();
      if (!quiet) HapticFeedback.heavyImpact();
      if (started) await capture.cancel();
    } finally {
      _ending = false;
    }
  }

  void _reset() {
    _tick?.cancel();
    _tick = null;
    _levels?.cancel();
    _levels = null;
    _watch?.stop();
    _watch = null;
    _origin = null;
    phase = VoiceRecordPhase.idle;
    slide = 0;
    lift = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    if (recording) unawaited(capture.cancel());
    _tick?.cancel();
    _levels?.cancel();
    super.dispose();
  }
}

/// What the composer shows instead of the text field while recording: the time, and either "slide to cancel" (held)
/// or a bin and the live level bars (locked).
class VoiceRecordingStrip extends StatelessWidget {
  const VoiceRecordingStrip({super.key, required this.controller});
  final VoiceRecordController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final locked = controller.phase == VoiceRecordPhase.locked;
    // On a computer the bin stands outside the strip, in the paperclip's place.
    final desk = context.onDesk;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final time = Text(
      formatVoiceDuration(controller.elapsed),
      style: AppText.labelMedium.copyWith(
        color: c.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return Container(
      height: 44,
      padding: const EdgeInsetsDirectional.only(start: Space.md, end: Space.sm),
      decoration: BoxDecoration(
        color: desk ? context.inset : c.bgSubtle,
        borderRadius: Radii.circular(Radii.full),
        border: desk ? Border.all(color: c.borderDefault) : null,
      ),
      child: Row(
        children: [
          if (desk) const SizedBox(width: Space.xs),
          if (locked && !desk) ...[
            Pressable(
              onTap: () => unawaited(controller.cancel()),
              borderRadius: Radii.full,
              semanticLabel: 'מחיקת ההקלטה',
              builder: (_, pressed) => SizedBox(
                width: 36,
                height: 36,
                child: AppGlyphIcon(
                  AppIcons.trash,
                  color: pressed ? c.actionDangerPressed : c.textDanger,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: Space.xs),
          ],
          const _RecordingDot(),
          const SizedBox(width: Space.sm),
          time,
          const SizedBox(width: Space.md),
          Expanded(
            child: locked
                ? _LiveLevels(levels: controller.levels, color: c.textBrand)
                : Opacity(
                    opacity: (1 - controller.slide * 1.2).clamp(0.0, 1.0),
                    child: Transform.translate(
                      // Follows the finger toward the reading side.
                      offset: Offset(
                        (rtl ? 1 : -1) *
                            controller.slide *
                            VoiceRecordController.cancelDistance *
                            0.6,
                        0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppGlyphIcon(AppIcons.back, size: 18, color: c.textSecondary),
                          Flexible(
                            child: Text(
                              'החליקו לביטול',
                              maxLines: 1,
                              overflow: TextOverflow.fade,
                              softWrap: false,
                              style: AppText.bodySmall.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// The red "recording" dot, breathing.
class _RecordingDot extends StatefulWidget {
  const _RecordingDot();

  @override
  State<_RecordingDot> createState() => _RecordingDotState();
}

class _RecordingDotState extends State<_RecordingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FadeTransition(
      opacity: Tween(
        begin: 1.0,
        end: 0.35,
      ).animate(CurvedAnimation(parent: _a, curve: Curves.easeInOut)),
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: c.actionDanger,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// The newest levels as bars, the latest on the right (a timeline, like the player), scrolling in as they are heard.
class _LiveLevels extends StatelessWidget {
  const _LiveLevels({required this.levels, required this.color});
  final List<double> levels;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, box) {
        final count = math.max(1, (box.maxWidth / 5).floor());
        final recent = levels.length > count
            ? levels.sublist(levels.length - count)
            : levels;
        return VoiceWaveform(
          waveform: [
            ...List.filled(count - recent.length, 0),
            for (final l in recent) (l * 100).round(),
          ],
          progress: 1,
          played: color,
          unplayed: color,
          height: 24,
        );
      },
    );
  }
}

/// The lock above the held mic: slide up to it to record without holding.
class VoiceLockHint extends StatelessWidget {
  const VoiceLockHint({super.key, required this.lift});

  /// How far the finger moved toward it, 0..1.
  final double lift;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 40,
      height: 92,
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(Radii.full),
        border: Border.all(color: c.borderDefault),
        boxShadow: [
          BoxShadow(
            color: c.textPrimary.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Transform.translate(
            offset: Offset(0, -6 * lift),
            child: AppGlyphIcon(
              AppIcons.lock,
              size: 20,
              color: Color.lerp(c.textSecondary, c.textBrand, lift),
            ),
          ),
          const Spacer(),
          Opacity(
            opacity: 1 - lift,
            child: AppGlyphIcon(AppIcons.chevronUp, size: 20, color: c.textTertiary),
          ),
        ],
      ),
    );
  }
}

/// The composer's round button at the end: send when there is text (or a locked recording), otherwise the mic.
/// The mic is pressed and held, so it listens to the raw pointer rather than taps.
class ComposerActionButton extends StatelessWidget {
  const ComposerActionButton({
    super.key,
    required this.showMic,
    required this.canSend,
    required this.onSend,
    this.voice,
  });

  final bool showMic;
  final bool canSend;
  final VoidCallback onSend;
  final VoiceRecordController? voice;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final v = voice;
    final holding = v?.phase == VoiceRecordPhase.holding;
    final lockedSend = v?.phase == VoiceRecordPhase.locked;
    // On a computer the mic at rest is quiet: the filled button of the view is another one.
    final quiet = context.onDesk && !holding;

    if (showMic && v != null && !lockedSend) {
      final rtl = Directionality.of(context) == TextDirection.rtl;
      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          if (holding)
            Positioned(
              bottom: 64 + 16 * v.lift,
              child: VoiceLockHint(lift: v.lift),
            ),
          Semantics(
            button: true,
            label: 'הקלטת הודעה קולית: החזיקו כדי להקליט',
            child: Listener(
              onPointerDown: (e) => v.press(e.position),
              onPointerMove: (e) => v.move(e.position, rtl: rtl),
              onPointerUp: (_) => v.release(),
              onPointerCancel: (_) => unawaited(v.cancel(quiet: true)),
              child: SizedBox(
                width: 44,
                height: 44,
                child: OverflowBox(
                  maxWidth: 64,
                  maxHeight: 64,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    curve: AppMotion.curve,
                    // Grows under the finger, so it shows past the thumb while held.
                    width: holding ? 64 : 44,
                    height: holding ? 64 : 44,
                    decoration: BoxDecoration(
                      color: quiet ? c.bgAccentSubtle : c.actionPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: AppGlyphIcon(
                      AppIcons.mic,
                      color: quiet ? c.textBrand : c.textOnPrimary,
                      size: holding ? 30 : 24,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final enabled = canSend || lockedSend;
    return Pressable(
      onTap: enabled
          ? (lockedSend ? () => unawaited(v!.send()) : onSend)
          : null,
      borderRadius: Radii.full,
      semanticLabel: lockedSend ? 'שליחת ההקלטה' : 'שליחה',
      builder: (_, pressed) => AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: enabled
              ? (pressed ? c.actionPrimaryPressed : c.actionPrimary)
              : c.actionPrimaryDisabled,
          shape: BoxShape.circle,
        ),
        child: AppGlyphIcon(
          AppIcons.send,
          color: enabled ? c.textOnPrimary : c.textDisabled,
        ),
      ),
    );
  }
}

/// Shows [message] the way the composer tells the person something while recording.
void showVoiceHint(BuildContext context, String message) => AppToast.show(
  context,
  message,
  tone: FeedbackTone.neutral,
  duration: const Duration(seconds: 3),
);
