import 'package:file_selector/file_selector.dart';
import 'package:inkmind_ui/theme/app_theme.dart';
import 'package:inkmind_ui/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../export/engine_events.dart';
import '../export/export_session.dart';
import '../export/export_step.dart';
import '../widgets/step_layout.dart';
import '../widgets/words.dart';

/// The iPhone backups that are on the computer already, for whoever does not want to wait for a new copy.
class BackupsView extends StatelessWidget {
  const BackupsView({super.key, required this.session, required this.step});

  final ExportSession session;
  final BackupsStep step;

  Future<void> _pickFolder() async {
    final folder = await getDirectoryPath(confirmButtonText: 'לבחור');
    if (folder != null) await session.lookInFolder(folder);
  }

  @override
  Widget build(BuildContext context) {
    final backups = step.backups;
    final some = backups != null && backups.isNotEmpty;
    final closed = step.closed ? session.tools.openFileAccess : null;
    return StepLayout(
      title: some
          ? 'בחרו גיבוי'
          : backups == null
          ? 'מחפשים גיבויים במחשב'
          : closed != null
          ? 'ה־Mac לא מראה את הגיבויים'
          : 'לא מצאנו גיבוי במחשב הזה',
      words: some || backups == null
          ? null
          : closed != null
          ? 'בהגדרות, תחת פרטיות ואבטחה, תנו לתוכנה הזו גישה מלאה לדיסק, ואז חפשו שוב.'
          : 'אפשר לבחור תיקייה שיש בה גיבוי של iPhone, או לחבר את ה־iPhone עצמו.',
      actions: [
        if (closed != null && !some) ...[
          AppButton(label: 'לפתוח את ההגדרות', onPressed: closed),
          AppButton(label: 'לחפש שוב', style: AppButtonStyle.secondary, onPressed: session.lookForBackups),
        ] else if (backups != null)
          AppButton(label: 'לבחור תיקייה', style: some ? AppButtonStyle.secondary : AppButtonStyle.primary, onPressed: _pickFolder),
        AppButton(label: 'לחבר iPhone', style: AppButtonStyle.tertiary, onPressed: session.lookForPhone),
      ],
      children: [
        const SizedBox(height: Space.xl),
        if (backups == null) const WaitingLine('עוד רגע'),
        if (step.nothingThere) ...[
          const AppBanner(tone: FeedbackTone.warning, message: 'בתיקייה שבחרתם אין גיבוי של iPhone.'),
          const SizedBox(height: Space.lg),
        ],
        for (final backup in backups ?? const <BackupSource>[]) _BackupRow(backup, onTap: () => session.choose(backup)),
      ],
    );
  }
}

class _BackupRow extends StatelessWidget {
  const _BackupRow(this.backup, {required this.onTap});

  final BackupSource backup;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final date = backup.date;
    final details = [if (date != null) dayWords(date), if (backup.encrypted) 'עם סיסמה'].join(', ');
    return Column(
      children: [
        Pressable(
          onTap: onTap,
          borderRadius: Radii.inner,
          motion: PressMotion.none,
          hoverTint: true,
          semanticLabel: '${backup.name}, $details',
          builder: (context, _) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.md),
            child: Row(
              children: [
                AppGlyphIcon(AppIcons.archive, color: c.textBrand),
                const SizedBox(width: Space.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(backup.name, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                      if (details.isNotEmpty) Text(details, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                AppGlyphIcon(AppIcons.forward, size: 20, color: c.iconSecondary),
              ],
            ),
          ),
        ),
        Container(height: 1, color: c.borderHair),
      ],
    );
  }
}
