import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../play_widgets.dart';

class NavigationSection extends StatefulWidget {
  const NavigationSection({super.key});

  @override
  State<NavigationSection> createState() => _NavigationSectionState();
}

class _NavigationSectionState extends State<NavigationSection> {
  int _top = 1;
  int _side = 1;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PlaySection(
      title: 'ניווט למחשב',
      note: 'רוחב המסך כאן צר, אז הסרגלים נגללים לרוחב. במחשב הם תופסים את כל הרוחב.',
      children: [
        PlayDemo(
          label: 'אייקונים מצוירים (24 ו־20)',
          child: Wrap(
            spacing: Space.lg,
            runSpacing: Space.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final g in AppGlyph.all) ...[
                AppGlyphIcon(g, size: 24, color: c.textBrand),
                AppGlyphIcon(g, size: 20, color: c.iconSecondary),
              ],
            ],
          ),
        ),
        PlayDemo(
          label: 'סרגל עליון',
          padded: false,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 900,
              child: TopNavbar(
                index: _top,
                onChanged: (i) => setState(() => _top = i),
                links: const [
                  NavLinkData(label: 'שיחות'),
                  NavLinkData(label: 'יומן'),
                  NavLinkData(label: 'לקוחות'),
                  NavLinkData(label: 'פרויקטים'),
                  NavLinkData(label: 'הגדרות'),
                ],
                actions: [
                  AppIconButton(
                    icon: AppIcons.search,
                    onPressed: () {},
                    semanticLabel: 'חיפוש',
                  ),
                  AppIconButton(
                    icon: AppIcons.bell,
                    onPressed: () {},
                    semanticLabel: 'התראות',
                    badge: true,
                  ),
                ],
                profileInitials: 'דכ',
              ),
            ),
          ),
        ),
        PlayDemo(
          label: 'ניווט צד',
          padded: false,
          child: Container(
            color: c.bgCanvas,
            height: 520,
            alignment: AlignmentDirectional.centerStart,
            child: SideNavigation(
              index: _side,
              onChanged: (i) => setState(() => _side = i),
              profileName: 'דנה כהן',
              profileRole: 'בעלת הסטודיו',
              profileInitials: 'דכ',
              items: const [
                SideNavItemData(icon: AppIcons.chat, label: 'שיחות'),
                SideNavItemData(icon: AppIcons.calendar, label: 'יומן'),
                SideNavItemData(icon: AppIcons.users, label: 'לקוחות'),
                SideNavItemData(icon: AppIcons.folder, label: 'פרויקטים'),
                SideNavItemData(icon: AppIcons.sliders, label: 'הגדרות'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
