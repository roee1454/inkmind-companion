import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/logic/artist_move.dart';
import '../../calendar/modals/calendar_sheet_frame.dart' show CalSwitchRow;
import '../../calendar/state/calendar_state.dart' show artistsProvider;
import '../../chats/modals/sheet_frame.dart';
import '../data/project_models.dart';
import '../state/projects_state.dart';
import '../widgets/project_widgets.dart';

/// `POST /projects/:id/artist`: the project goes to another artist, with its open appointments unless staff say otherwise.
/// The bot books the project's next sessions with whoever holds it. Pops true once it moved.
class ProjectArtistSheet extends ConsumerStatefulWidget {
  const ProjectArtistSheet({super.key, required this.detail});
  final ProjectDetail detail;

  @override
  ConsumerState<ProjectArtistSheet> createState() => _ProjectArtistSheetState();
}

class _ProjectArtistSheetState extends ConsumerState<ProjectArtistSheet> {
  String? _staffId;
  bool _appointments = true, _notify = true, _allow = false, _saving = false;

  /// The server's "not free", naming each appointment the new artist cannot take as it stands.
  String? _refused;
  String? _banner;

  Future<void> _save(String name) async {
    setState(() {
      _saving = true;
      _banner = null;
    });
    try {
      final r = await ref.read(projectActionsProvider).moveToArtist(
        widget.detail.id,
        staffId: _staffId!,
        moveAppointments: _appointments,
        allowException: _refused != null && _allow,
        notifyCustomer: _notify,
      );
      if (!mounted) return;
      final done = switch (r.appointments) {
        0 => 'הפרויקט הועבר ל$name',
        1 => 'הפרויקט והתור הפתוח שלו הועברו ל$name',
        final n => 'הפרויקט ו־$n התורים הפתוחים שלו הועברו ל$name',
      };
      AppToast.show(context, movedMessage(done, r.told), tone: r.told.missed ? FeedbackTone.warning : FeedbackTone.success);
      Navigator.of(context).pop(true);
    } on AppError catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (e.code == 'artist_not_available') {
          _refused = e.message;
          _allow = false;
        } else {
          _banner = e.message;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = widget.detail;
    final staff = ref.watch(artistsProvider);
    final all = staff.value ?? const [];
    final others = [for (final s in all) if (s.id != d.primaryStaffId) s];
    // Only active members are listed: a project of someone who left is one of the reasons to come here.
    final current = all.where((s) => s.id == d.primaryStaffId).firstOrNull;
    final chosen = others.where((s) => s.id == _staffId).firstOrNull;
    final now = DateTime.now();
    final ahead = d.timeline.where((a) => (a.status == 'pending' || a.status == 'confirmed') && a.start.isAfter(now)).length;

    void choose(String id) => setState(() {
      _staffId = id;
      _refused = null;
      _allow = false;
    });
    final desk = context.onDesk;

    return SheetFrame(
      title: 'העברה למקעקע אחר',
      subtitle: desk ? d.title : null,
      footer: SheetActions(
        primaryLabel: _saving
            ? (desk ? 'מעבירים…' : 'מעביר…')
            : chosen == null
            ? 'העברה'
            : _refused != null
            ? 'העברה ל${chosen.firstName} כחריגה'
            : 'העברה ל${chosen.firstName}',
        onPrimary: _saving || chosen == null || (_refused != null && !_allow) ? null : () => _save(chosen.firstName),
        secondaryLabel: 'ביטול',
        onSecondary: _saving ? null : () => Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_banner != null) ...[AppBanner(message: _banner!, tone: FeedbackTone.danger), const SizedBox(height: Space.lg)],
          if (!desk) ...[Text(d.title, style: AppText.labelMedium.copyWith(color: c.textPrimary)), const SizedBox(height: Space.xs)],
          Text(
            '${d.primaryStaffId == null ? 'הפרויקט עוד לא משויך למקעקע' : 'כרגע אצל ${current?.name ?? 'מקעקע שכבר לא פעיל'}'}${context.onPhone ? '' : '. התורים הבאים של הפרויקט ייקבעו אצל מי שיקבל אותו.'}',
            style: context.under.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: Space.lg),
          const SheetLabel('עובר אל'),
          if (staff.isLoading)
            const AppLoading.part(height: 120)
          else if (staff.hasError)
            const AppBanner(message: 'לא הצלחנו לטעון את רשימת הצוות. נסו שוב.', tone: FeedbackTone.danger)
          else if (others.isEmpty)
            Text('אין בסטודיו מקעקע נוסף להעביר אליו.', style: context.under.copyWith(color: c.textSecondary))
          else if (desk)
            AppDropdown<String>(
              hint: 'בחרו מקעקע',
              value: _staffId,
              options: [for (final s in others) (s.name, s.id)],
              onChanged: _saving ? null : (id) => id == null ? null : choose(id),
            )
          else
            for (final s in others)
              OptionTile(title: s.name, leading: AppIcons.user, selected: s.id == _staffId, onTap: _saving ? null : () => choose(s.id)),
          if (chosen != null) ...[
            if (ahead > 0) ...[
              SizedBox(height: desk ? Space.lg : Space.md),
              CalSwitchRow(
                title: ahead == 1 ? 'להעביר גם את התור הפתוח' : 'להעביר גם את התורים הפתוחים',
                subtitle: ahead == 1 ? 'תור אחד שעוד לא התקיים' : '$ahead תורים שעוד לא התקיימו',
                value: _appointments,
                onChanged: _saving
                    ? null
                    : (v) => setState(() {
                        _appointments = v;
                        _refused = null;
                        _allow = false;
                      }),
              ),
            ],
            if (_refused != null) ...[
              const SizedBox(height: Space.lg),
              AppBanner(message: _refused!, tone: FeedbackTone.warning),
              const SizedBox(height: Space.md),
              CalSwitchRow(title: 'לאשר חריגה', subtitle: 'התורים האלה יסומנו כחריגה ביומן', value: _allow, onChanged: _saving ? null : (v) => setState(() => _allow = v)),
            ],
            const SizedBox(height: Space.lg),
            CalSwitchRow(
              title: 'לעדכן את הלקוח',
              subtitle: ahead > 0 && _appointments
                  ? 'הודעה בוואטסאפ על המעבר ל${chosen.firstName}, עם שאלה אם זה בסדר'
                  : 'הודעה קצרה בוואטסאפ עם השם של ${chosen.firstName}',
              value: _notify,
              onChanged: _saving ? null : (v) => setState(() => _notify = v),
            ),
          ],
        ],
      ),
    );
  }
}
