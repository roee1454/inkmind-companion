import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_desk.dart';
import 'motion/ink_check.dart';
import 'motion/ink_squiggle.dart';

/// A thin strip at the top of a screen while it catches up with the server (reconnecting, syncing): the squiggle runs
/// at its start beside [label]. When [syncing] turns false the squiggle becomes a check that writes itself beside
/// [doneLabel], and a second later the strip folds away. Nothing shows while nothing is syncing.
class AppSyncStrip extends StatefulWidget {
  const AppSyncStrip({super.key, required this.syncing, required this.label, this.doneLabel = 'מעודכן'});

  final bool syncing;
  final String label;
  final String doneLabel;

  /// How long the check stays before the strip folds.
  static const hold = Duration(milliseconds: 1000);

  @override
  State<AppSyncStrip> createState() => _AppSyncStripState();
}

enum _Phase { hidden, syncing, done }

class _AppSyncStripState extends State<AppSyncStrip> {
  late _Phase _phase = widget.syncing ? _Phase.syncing : _Phase.hidden;
  Timer? _fold;

  @override
  void didUpdateWidget(AppSyncStrip old) {
    super.didUpdateWidget(old);
    if (widget.syncing && _phase != _Phase.syncing) {
      _fold?.cancel();
      setState(() => _phase = _Phase.syncing);
    } else if (!widget.syncing && _phase == _Phase.syncing) {
      setState(() => _phase = _Phase.done);
      _fold = Timer(AppSyncStrip.hold, () {
        if (mounted) setState(() => _phase = _Phase.hidden);
      });
    }
  }

  @override
  void dispose() {
    _fold?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // In a card it is one quiet line under the card's head.
    final desk = context.onCard;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Widget strip = _phase == _Phase.hidden
        ? const SizedBox(width: double.infinity)
        : Container(
            width: double.infinity,
            color: desk ? null : c.bgAccentSubtle,
            padding: desk ? const EdgeInsets.fromLTRB(DeskSizes.edge, 0, DeskSizes.edge, Space.sm) : const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
            child: Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                    height: 20,
                    child: Center(
                      child: _phase == _Phase.syncing
                          ? const InkSquiggle(width: 30, strokeWidth: 2.2)
                          : InkCheck(size: 20, color: c.textBrand),
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Text(
                      _phase == _Phase.syncing ? widget.label : widget.doneLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: desk ? context.under.copyWith(color: c.textSecondary) : AppText.labelMedium.copyWith(color: c.textBrand),
                    ),
                  ),
                ],
              ),
            ),
          );
    return ClipRect(
      child: AnimatedSize(
        duration: reduced ? Duration.zero : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: AlignmentDirectional.topStart,
        child: strip,
      ),
    );
  }
}
