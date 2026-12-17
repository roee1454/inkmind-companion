import 'package:material_ui/material_ui.dart';

import '../../ui/ui.dart';
import '../play_widgets.dart';

class MenusSection extends StatefulWidget {
  const MenusSection({super.key});

  @override
  State<MenusSection> createState() => _MenusSectionState();
}

class _MenusSectionState extends State<MenusSection> {
  String _last = '';

  List<AppMenuEntry> get _entries => [
    AppMenuEntry(label: 'עריכה', icon: AppIcons.edit, onSelected: () => setState(() => _last = 'עריכה')),
    AppMenuEntry(label: 'שינוי מועד', icon: AppIcons.calendar, onSelected: () => setState(() => _last = 'שינוי מועד')),
    AppMenuEntry(label: 'העתקת קישור', icon: AppIcons.copy, onSelected: () => setState(() => _last = 'העתקת קישור')),
    AppMenuEntry(label: 'מושבת', icon: AppIcons.link, enabled: false, onSelected: () {}),
    AppMenuEntry(label: 'ביטול התור', icon: AppIcons.trash, danger: true, onSelected: () => setState(() => _last = 'ביטול התור')),
  ];

  @override
  Widget build(BuildContext context) {
    return PlaySection(
      title: 'תפריטים',
      children: [
        PlayDemo(
          label: 'תפריט צף',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppMenuButton(
              entries: _entries,
              builder: (context, toggle) => AppButton(
                label: 'פעולות',
                icon: AppIcons.more,
                style: AppButtonStyle.inverse,
                size: AppButtonSize.small,
                onPressed: toggle,
              ),
            ),
          ),
        ),
        PlayDemo(
          label: 'בורר בגלולה (למשל חודש)',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppMenuPill(
              label: 'דצמבר 2026',
              semanticLabel: 'בחירת חודש',
              entries: [
                for (final m in const ['דצמבר 2026', 'נובמבר 2026', 'אוקטובר 2026'])
                  AppMenuEntry(label: m, onSelected: () => setState(() => _last = m)),
              ],
            ),
          ),
        ),
        PlayDemo(
          label: 'גיליון פעולות',
          child: AppButton(
            label: 'פתיחת גיליון פעולות',
            style: AppButtonStyle.secondary,
            expand: true,
            onPressed: () => showAppActionSheet(context, entries: _entries),
          ),
        ),
        if (_last.isNotEmpty) Text('נבחר: $_last'),
      ],
    );
  }
}
