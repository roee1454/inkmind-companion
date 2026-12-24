import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/app_phone.dart';
import '../data/team_models.dart';
import '../logic/team_format.dart';

/// A member's working week on a computer, every day of it with its shifts: seven columns side by side ([strip]), or a line
/// a day where the place is narrow.
class MemberWeek extends StatelessWidget {
  const MemberWeek({super.key, required this.windows, required this.strip});

  final List<WorkWindow> windows;
  final bool strip;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (windows.isEmpty) return Text('לא הוגדרו שעות עבודה.', style: context.under.copyWith(color: c.textSecondary));
    final week = fullWeek(windows);
    final hours = AppText.labelMedium.copyWith(color: c.textPrimary);
    final closed = Text('סגור', style: context.under.copyWith(color: c.textTertiary));

    if (strip) {
      return Container(
        padding: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderHair))),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (day, shifts)) in week.indexed)
                Expanded(
                  child: MergeSemantics(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: i == 0 ? null : BoxDecoration(border: BorderDirectional(start: BorderSide(color: c.borderHair))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(day, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.under.copyWith(color: c.textSecondary)),
                          if (shifts.isEmpty) closed,
                          for (final (n, w) in shifts.indexed)
                            Padding(
                              padding: EdgeInsets.only(top: n == 0 ? 0 : 6),
                              child: Text('${shiftWords(w).$1}\n${shiftWords(w).$2}', style: hours),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (day, shifts) in week)
          MergeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(vertical: Space.sm),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderHair))),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(day, style: context.under.copyWith(color: c.textSecondary))),
                  if (shifts.isEmpty)
                    closed
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [for (final w in shifts) Text('${shiftWords(w).$1} ${shiftWords(w).$2}', style: hours)],
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
