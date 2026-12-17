import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../play_widgets.dart';

/// The motion toolkit wrapped around plain Flutter widgets, to show it works on anything. The app's own components
/// (Pressable, AppBottomNav, AppSegmentedControl, AppTabs, sheets, AppToast) already use it.
class MotionSection extends StatefulWidget {
  const MotionSection({super.key});

  @override
  State<MotionSection> createState() => _MotionSectionState();
}

class _MotionSectionState extends State<MotionSection> with SingleTickerProviderStateMixin {
  int _view = 0;
  int _taps = 0;
  bool _toast = true;
  late final AnimationController _drawer = AnimationController.unbounded(vsync: this, value: 1);

  @override
  void dispose() {
    _drawer.dispose();
    super.dispose();
  }

  void _openDrawer() {
    final config = TactileMotionConfig.of(context);
    _drawer.animateWith(SpringSimulation(config.spring(), _drawer.value, 1, _drawer.velocity));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PlaySection(
      title: 'תנועה טקטילית',
      note: 'כל המספרים ב-TactileMotionConfig. כאן הרכיבים עוטפים ווידג\'טים רגילים של Flutter, בלי לשנות אותם.',
      children: [
        PlayDemo(
          label: 'TactileSpringWrapper סביב FilledButton ו-Chip',
          child: Wrap(
            spacing: Space.md,
            runSpacing: Space.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TactileSpringWrapper(
                child: FilledButton(onPressed: () => setState(() => _taps++), child: Text('נלחץ $_taps פעמים')),
              ),
              TactileSpringWrapper(
                child: ActionChip(label: const Text('צ\'יפ רגיל'), onPressed: () => setState(() => _taps++)),
              ),
            ],
          ),
        ),
        PlayDemo(
          label: 'ScrubbableNavWrapper סביב שורת טקסטים',
          child: DecoratedBox(
            decoration: BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(Radii.md)),
            child: ScrubbableNavWrapper(
              itemCount: 4,
              selectedIndex: _view,
              onSelected: (i) => setState(() => _view = i),
              padding: const EdgeInsets.all(Space.xs),
              indicatorHeight: 40,
              indicatorTop: 0,
              indicator: DecoratedBox(
                decoration: BoxDecoration(color: c.bgSurface, borderRadius: Radii.circular(Radii.sm)),
              ),
              builder: (context, current) => SizedBox(
                height: 40,
                child: Row(
                  children: [
                    for (final (i, label) in const ['יום', 'שבוע', 'חודש', 'שנה'].indexed)
                      Expanded(
                        child: Center(
                          child: Text(
                            label,
                            style: AppText.labelMedium.copyWith(color: i == current ? c.textPrimary : c.textSecondary),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        PlayDemo(
          label: 'ElasticSheetWrapper כמגירת צד (נסגרת שמאלה)',
          padded: false,
          child: SizedBox(
            height: 200,
            child: ClipRect(
              child: Stack(
                children: [
                  Center(child: AppButton(label: 'לפתוח את המגירה', style: AppButtonStyle.secondary, onPressed: _openDrawer)),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 220,
                    child: ElasticSheetWrapper(
                      controller: _drawer,
                      closeDirection: AxisDirection.left,
                      overflowColor: c.bgSurface,
                      onDismiss: () {},
                      child: Container(
                        color: c.bgSurface,
                        padding: const EdgeInsets.all(Space.lg),
                        child: Text('גוררים אותי שמאלה כדי לסגור, או ימינה כדי למתוח', style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        PlayDemo(
          label: 'TactileToastWrapper סביב Card',
          child: SizedBox(
            height: 96,
            child: _toast
                ? TactileToastWrapper(
                    onDismissed: () => setState(() => _toast = false),
                    child: const Card(child: ListTile(title: Text('מחליקים אותי למעלה או הצידה'))),
                  )
                : Center(child: AppButton(label: 'להחזיר', style: AppButtonStyle.secondary, onPressed: () => setState(() => _toast = true))),
          ),
        ),
      ],
    );
  }
}
