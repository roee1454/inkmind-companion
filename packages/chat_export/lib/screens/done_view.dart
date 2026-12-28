import 'package:file_selector/file_selector.dart';
import 'package:inkmind_ui/theme/app_theme.dart';
import 'package:inkmind_ui/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../export/engine_events.dart';
import '../export/export_session.dart';
import '../export/export_step.dart';
import '../export/folders.dart';
import '../widgets/step_layout.dart';
import '../widgets/words.dart';

/// The file: what is in it, where it stands, and what to do with it.
class DoneView extends StatelessWidget {
  const DoneView({super.key, required this.session, required this.step});

  final ExportSession session;
  final DoneStep step;

  Future<void> _saveElsewhere() async {
    final place = await getSaveLocation(
      suggestedName: step.file?.uri.pathSegments.last ?? Folders.fileName(session.now()),
      confirmButtonText: 'לשמור',
    );
    if (place != null) await session.saveTo(place.path);
  }

  @override
  Widget build(BuildContext context) {
    final file = step.file;
    return StepLayout(
      title: 'הקובץ מוכן',
      words: file == null ? 'אי אפשר היה לשמור אותו בתיקיית ההורדות. בחרו איפה לשמור.' : null,
      beside: _Facts(step.summary, fromPhone: step.fromPhone),
      actions: file == null
          ? [AppButton(label: 'לבחור איפה לשמור', onPressed: _saveElsewhere)]
          : [
              AppButton(label: 'לפתוח את התיקייה', onPressed: session.showFile),
              AppButton(label: 'לשמור במקום אחר', style: AppButtonStyle.secondary, onPressed: _saveElsewhere),
              AppButton(label: 'ייצוא נוסף', style: AppButtonStyle.tertiary, onPressed: session.lookForPhone),
            ],
      children: [
        if (file != null) ...[
          const SizedBox(height: Space.lg),
          _FileLine(name: file.uri.pathSegments.last, folder: file.parent.path),
          const SizedBox(height: Space.xl),
          Text(
            'עכשיו פותחים את האפליקציה בדפדפן של המחשב הזה, נכנסים להגדרות, להיסטוריית שיחות, ולוחצים על בחירת קובץ השיחות.',
            style: AppText.bodyLarge.copyWith(color: context.colors.textPrimary),
          ),
          const SizedBox(height: Space.md),
          Text(
            'יש בו שיחות פרטיות. אחרי שהן באפליקציה, מחקו אותו מהמחשב.',
            style: AppText.bodyLarge.copyWith(color: context.colors.textSecondary),
          ),
        ],
        if (step.saveFailed) ...[
          const SizedBox(height: Space.xl),
          const AppBanner(tone: FeedbackTone.danger, message: 'אי אפשר לשמור שם. בחרו תיקייה אחרת.'),
        ],
      ],
    );
  }
}

class _FileLine extends StatelessWidget {
  const _FileLine({required this.name, required this.folder});

  final String name;
  final String folder;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        AppGlyphIcon(AppIcons.fileText, size: 32, color: c.textBrand),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                textDirection: TextDirection.ltr,
                style: AppText.labelLarge.copyWith(color: c.textPrimary),
              ),
              Text(
                folder,
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodySmall.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What came out, so that a wrong phone or a missing year is seen here and not in the app.
class _Facts extends StatelessWidget {
  const _Facts(this.summary, {required this.fromPhone});

  final ExportSummary summary;
  final bool fromPhone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ExportSummary(:since, :until) = summary;
    final rows = [
      ('שיחות', count(summary.chats)),
      ('הודעות', count(summary.messages)),
      ('עם שם מאנשי הקשר', count(summary.named)),
      if (since != null) ('מאז', monthWords(since)),
      if (until != null) ('עד', monthWords(until)),
      if (summary.groups > 0) ('קבוצות שנשארו בחוץ', count(summary.groups)),
      if (summary.withoutNumber > 0) ('שיחות בלי מספר שנשארו בחוץ', count(summary.withoutNumber)),
    ];
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: Space.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const InkCheck(size: 88),
            const SizedBox(height: Space.xl),
            for (final (i, (label, value)) in rows.indexed) ...[
              if (i > 0) Container(height: 1, color: c.borderDefault),
              KeyValueRow(label: label, value: value),
            ],
            if (fromPhone) ...[
              const SizedBox(height: Space.lg),
              Text('אפשר לנתק את ה־iPhone', style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
            ],
          ],
        ),
      ),
    );
  }
}
