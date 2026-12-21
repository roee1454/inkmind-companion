import 'package:material_ui/material_ui.dart';

import '../../ui/ui.dart';
import '../play_widgets.dart';

class ButtonsSection extends StatefulWidget {
  const ButtonsSection({super.key});

  @override
  State<ButtonsSection> createState() => _ButtonsSectionState();
}

class _ButtonsSectionState extends State<ButtonsSection> {
  bool _loading = false;

  Future<void> _fakeSave() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return PlaySection(
      title: 'כפתורים',
      note: 'ראשי למעלה, משני ושלישוני למטה. כפתור ללא onPressed מוצג כמושבת.',
      children: [
        PlayDemo(
          label: 'ראשי / משני / שלישוני / הפוך / מחיקה',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AppButton(label: 'קביעת תור', onPressed: noop, expand: true),
              AppButton(label: 'שליחת הצעת מחיר', onPressed: noop, style: AppButtonStyle.secondary, expand: true),
              AppButton(label: 'ביטול', onPressed: noop, style: AppButtonStyle.tertiary, expand: true),
              AppButton(label: 'חזרה', onPressed: noop, style: AppButtonStyle.inverse, expand: true),
              AppButton(label: 'מחיקת לקוח', onPressed: noop, style: AppButtonStyle.danger, expand: true),
            ],
          ),
        ),
        PlayDemo(
          label: 'כניסה עם Google (בצבעים של Google) / טוען / מושבת',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              GoogleSignInButton(onPressed: noop),
              const GoogleSignInButton(onPressed: null, loading: true),
              const GoogleSignInButton(label: 'הצטרפות עם Google', onPressed: null),
            ],
          ),
        ),
        PlayDemo(
          label: 'גדלים ואייקון',
          child: PlayWrap(
            children: [
              AppButton(label: 'בינוני', onPressed: noop),
              AppButton(label: 'קטן', onPressed: noop, size: AppButtonSize.small),
              AppButton(label: 'הוספה', onPressed: noop, icon: AppIcons.plus),
              AppButton(label: 'שיחה', onPressed: noop, icon: AppIcons.chat, size: AppButtonSize.small, style: AppButtonStyle.secondary),
            ],
          ),
        ),
        PlayDemo(
          label: 'מושבתים וטעינה',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const AppButton(label: 'ראשי מושבת', onPressed: null, expand: true),
              const AppButton(label: 'שלישוני מושבת', onPressed: null, style: AppButtonStyle.tertiary, expand: true),
              AppButton(label: 'שמירה', onPressed: _fakeSave, loading: _loading, expand: true),
            ],
          ),
        ),
        PlayDemo(
          label: 'כפתור אייקון',
          child: PlayWrap(
            children: [
              AppIconButton(icon: AppIcons.search, onPressed: noop, semanticLabel: 'חיפוש'),
              AppIconButton(icon: AppIcons.bell, onPressed: noop, semanticLabel: 'התראות', badge: true),
              const AppIconButton(icon: AppIcons.more, onPressed: null, semanticLabel: 'עוד'),
            ],
          ),
        ),
        PlayDemo(
          label: 'כפתור חזרה',
          child: PlayWrap(children: [AppBackButton(onPressed: noop)]),
        ),
      ],
    );
  }
}
