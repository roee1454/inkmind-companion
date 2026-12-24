import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/analytics_models.dart';
import '../logic/analytics_text.dart';
import '../state/analytics_state.dart';

/// Where each tracked link belongs.
const _places = <String, String>{
  'instagram': 'לביו של האינסטגרם',
  'tiktok': 'לביו של הטיקטוק',
  'facebook': 'לעמוד הפייסבוק',
  'google': 'לפרופיל העסק בגוגל',
  'website': 'לכפתור הוואטסאפ באתר',
};

/// The tracked links: one WhatsApp link per place the studio advertises. Whoever opens one starts the conversation with
/// words that name the place, so the inquiry is counted to it.
Future<void> showSourceLinksSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: 'קישורים למעקב',
  subtitle: context.explain('קישור וואטסאפ נפרד לכל מקום שבו הסטודיו מפרסם. מי שנכנס דרכו נספר למקום הזה.'),
  body: const _Links(),
);

class _Links extends ConsumerWidget {
  const _Links();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final desk = context.onDesk;
    final links = ref.watch(sourceLinksProvider);
    return switch (links) {
      AsyncValue(:final value?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (value.phone == null) ...[
            const AppBanner(
              message: 'לא הצלחנו לקרוא את מספר הוואטסאפ של הסטודיו, אז אין עדיין קישורים להעתקה. בדקו את החיבור לוואטסאפ בהגדרות.',
              tone: FeedbackTone.warning,
            ),
            const SizedBox(height: Space.md),
          ],
          FlushRows(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final link in value.links) _LinkRow(link: link, showDivider: !desk || link != value.links.last)]),
          ),
          if (!context.onPhone)
            Padding(
              padding: desk ? const EdgeInsets.only(top: Space.md) : const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.lg),
              child: Text(
                'כל קישור פותח שיחה עם הודעה מוכנה, למשל "${value.links.isEmpty ? 'היי, הגעתי מהאינסטגרם' : value.links.first.text}". המקור נרשם כשהלקוח שולח אותה כמו שהיא.',
                style: context.under.copyWith(color: c.textSecondary),
              ),
            ),
        ],
      ),
      AsyncValue(error: != null) => AppEmptyState(
        icon: AppIcons.link,
        title: 'לא הצלחנו לטעון את הקישורים',
        description: 'יש בעיה בחיבור לשרת. נסו שוב.',
        actionLabel: 'ניסיון חוזר',
        onAction: () => ref.invalidate(sourceLinksProvider),
      ),
      _ when desk => const _DeskLoading(),
      _ => const Padding(
        padding: EdgeInsets.all(Space.lg),
        child: Column(
          spacing: Space.md,
          children: [AppSkeleton(height: 48), AppSkeleton(height: 48), AppSkeleton(height: 48)],
        ),
      ),
    };
  }
}

/// The rows of a computer's dialog before the links arrive: as high as they will be, so the dialog does not jump.
class _DeskLoading extends StatelessWidget {
  const _DeskLoading();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, _) in _places.keys.indexed)
        Container(
          height: 61,
          decoration: i == _places.length - 1 ? null : BoxDecoration(border: Border(bottom: BorderSide(color: context.colors.borderHair))),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Space.sm,
                  children: [AppSkeleton(width: 70.0 + i * 23 % 40, height: 14), AppSkeleton(width: 130.0 + i * 31 % 50, height: 11)],
                ),
              ),
              const AppSkeleton(width: 84, height: 30, radius: 15),
            ],
          ),
        ),
    ],
  );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.link, required this.showDivider});

  final SourceLink link;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final url = link.url;
    final name = sourceName(link.source);
    Future<void> copy() => copyText(context, url!, done: 'הקישור של $name הועתק');
    return AppListRow(
      title: name,
      subtitle: context.explain(_places[link.source]),
      trailing: url == null
          ? null
          : AppButton(label: 'העתקה', icon: AppIcons.copy, style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: copy),
      showDivider: showDivider,
      onTap: url == null ? null : copy,
    );
  }
}
