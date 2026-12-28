import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/row_actions.dart' show providersOf;
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/modals/sheet_frame.dart';
import '../data/customer_models.dart';
import '../logic/customer_format.dart';
import '../state/customers_state.dart';

/// Opens the sheet that puts a customer on the studio's blacklist, or (with [current]) changes why they are on it.
/// [suggested] chooses a reason ahead, where the screen knows what just happened (a no-show). Resolves to the saved
/// customer, or null when the sheet was closed.
Future<Customer?> showBlacklistSheet(BuildContext context, {required String customerId, CustomerBlacklist? current, BlacklistReason? suggested}) =>
    showSheet<Customer>(context, (_) => BlacklistFormSheet(customerId: customerId, current: current, suggested: suggested));

/// What the list says about a blacklisted customer: what happened, who marked and when, and the ways to change the
/// mark or take it off. [known] is the mark as the caller has it, for a customer the list of marks has not loaded yet.
Future<void> showBlacklistDetails(
  BuildContext context,
  WidgetRef ref, {
  required String customerId,
  required String customerName,
  CustomerBlacklist? known,
  bool onCard = false,
}) async {
  final choice = await showSheet<_DetailsChoice>(
    context,
    (_) => _BlacklistDetailsSheet(customerId: customerId, customerName: customerName, known: known, onCard: onCard),
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case _DetailsChoice.edit:
      await showBlacklistSheet(context, customerId: customerId, current: ref.read(blacklistOfProvider(customerId)) ?? known);
    case _DetailsChoice.remove:
      await confirmUnblacklist(context, customerId: customerId, customerName: customerName);
    case _DetailsChoice.openCard:
      await context.push('${Paths.customers}/$customerId');
  }
}

/// Asks, then takes the customer off the list. True when the mark came off.
Future<bool> confirmUnblacklist(BuildContext context, {required String customerId, required String customerName}) async {
  final yes = await showAppDialog(
    context,
    title: 'להסיר מרשימת המושחרים?',
    body: 'האזהרה על $customerName תרד מכל המסכים. אפשר לסמן שוב בכל רגע.',
    confirmLabel: 'הסרה מהרשימה',
    cancelLabel: context.onDesk ? 'ביטול' : 'חזרה',
  );
  if (yes != true || !context.mounted) return false;
  try {
    await providersOf(context).read(blacklistProvider.notifier).clear(customerId);
    if (context.mounted) AppToast.show(context, 'הלקוח הוסר מרשימת המושחרים', tone: FeedbackTone.success);
    return true;
  } on AppError catch (e) {
    if (context.mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
    return false;
  }
}

/// After staff mark an appointment as a no-show: offers to put the customer on the list. The caller skips it for a
/// customer already on it. [context] must outlive the sheet that marked the no-show.
Future<void> offerBlacklistAfterNoShow(BuildContext context, {required String customerId, required String customerName}) async {
  final yes = await showAppDialog(
    context,
    title: 'לסמן את $customerName כלקוח מושחר?',
    body: 'התור סומן כ"לא הגיע". לקוח מושחר ממשיך לקבל שירות, והצוות רואה אזהרה בכל מקום שהוא מופיע.',
    confirmLabel: 'סימון כמושחר',
    cancelLabel: 'לא עכשיו',
  );
  if (yes != true || !context.mounted) return;
  await showBlacklistSheet(context, customerId: customerId, suggested: BlacklistReason.noShow);
}

enum _DetailsChoice { edit, remove, openCard }

class _BlacklistDetailsSheet extends ConsumerWidget {
  const _BlacklistDetailsSheet({required this.customerId, required this.customerName, required this.known, required this.onCard});

  final String customerId;
  final String customerName;
  final CustomerBlacklist? known;
  final bool onCard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    // The list of marks first; a caller that only knows the customer is marked gets the rest from the customer.
    final listed = ref.watch(blacklistOfProvider(customerId)) ?? known;
    final fetched = listed == null ? ref.watch(customerProvider(customerId)) : null;
    final mark = listed ?? fetched?.value?.blacklist;
    void pick(_DetailsChoice choice) => Navigator.of(context).pop(choice);
    if (mark == null && (fetched?.isLoading ?? false)) {
      return SheetFrame(title: 'לקוח מושחר', body: const Padding(padding: EdgeInsets.all(Space.xl), child: Center(child: AppSpinner())));
    }
    if (mark == null) {
      // The mark came off on another device while this sheet was open.
      return SheetFrame(
        title: customerName,
        body: Text('הלקוח כבר לא ברשימת המושחרים.', style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
        footer: AppButton(label: 'סגירה', style: AppButtonStyle.secondary, expand: true, onPressed: () => Navigator.of(context).pop()),
      );
    }
    if (context.onDesk) {
      Widget button(String label, _DetailsChoice choice, {AppGlyph? icon, AppButtonStyle style = AppButtonStyle.secondary}) =>
          Flexible(child: AppButton(label: label, icon: icon, style: style, onPressed: () => pick(choice)));
      return SheetFrame(
        title: 'לקוח מושחר',
        footer: Row(
          spacing: Space.sm,
          children: [
            button('עריכה', _DetailsChoice.edit, icon: AppIcons.edit),
            button('הסרה מהרשימה', _DetailsChoice.remove),
            if (!onCard) button('כרטיס הלקוח', _DetailsChoice.openCard, style: AppButtonStyle.tertiary),
          ],
        ),
        body: _words(context, mark),
      );
    }
    return SheetFrame(
      title: 'לקוח מושחר',
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.sm,
        children: [
          Row(
            spacing: Space.sm,
            children: [
              Expanded(
                child: AppButton(label: 'עריכה', icon: AppIcons.edit, style: AppButtonStyle.inverse, expand: true, onPressed: () => pick(_DetailsChoice.edit)),
              ),
              Expanded(
                child: AppButton(label: 'הסרה מהרשימה', style: AppButtonStyle.inverse, expand: true, onPressed: () => pick(_DetailsChoice.remove)),
              ),
            ],
          ),
          if (!onCard)
            AppButton(label: 'כרטיס הלקוח', icon: AppIcons.user, style: AppButtonStyle.tertiary, expand: true, onPressed: () => pick(_DetailsChoice.openCard)),
        ],
      ),
      body: _words(context, mark),
    );
  }

  Widget _words(BuildContext context, CustomerBlacklist mark) {
    final c = context.colors;
    final detail = mark.detail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppAvatar(initials: initialsOf(customerName), colorKey: customerId, blackened: true),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customerName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.titleSmall.copyWith(color: c.textPrimary)),
                  Text(blacklistByLine(mark), style: context.under.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Space.lg),
        Text('מה קרה', style: context.meta.copyWith(color: c.textSecondary)),
        const SizedBox(height: Space.xs),
        Text(mark.headline, style: (mark.inOwnWords ? AppText.bodyMedium : AppText.labelLarge).copyWith(color: c.textPrimary)),
        if (detail != null) ...[
          const SizedBox(height: Space.xs),
          Text(detail, style: AppText.bodySmall.copyWith(color: c.textPrimary)),
        ],
        const SizedBox(height: Space.lg),
        Text(
          mark.byBot
              ? 'אם הבוט טעה, אפשר להסיר את הסימון. הלקוח ממשיך לקבל שירות כרגיל, גם מהבוט.'
              : 'הלקוח ממשיך לקבל שירות כרגיל, גם מהבוט. הסימון הוא אזהרה לצוות.',
          style: context.under.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Mark a customer, or change the mark: what happened (one of four reasons) and a note. "Other" needs the note.
class BlacklistFormSheet extends ConsumerStatefulWidget {
  const BlacklistFormSheet({super.key, required this.customerId, this.current, this.suggested});

  final String customerId;

  /// Null to put a customer on the list.
  final CustomerBlacklist? current;
  final BlacklistReason? suggested;

  @override
  ConsumerState<BlacklistFormSheet> createState() => _BlacklistFormSheetState();
}

class _BlacklistFormSheetState extends ConsumerState<BlacklistFormSheet> {
  static const _noteMax = 500;

  late BlacklistReason? _reason = widget.current?.reason ?? widget.suggested;
  late final _note = TextEditingController(text: widget.current?.note ?? '');
  String? _reasonError;
  String? _noteError;
  String? _banner;
  bool _saving = false;

  bool get _editing => widget.current != null;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final reason = _reason;
    final note = _note.text.trim();
    if (reason == null) {
      setState(() => _reasonError = 'בחרו מה קרה');
      return;
    }
    if (reason == BlacklistReason.other && note.isEmpty) {
      setState(() => _noteError = 'כתבו בקצרה מה קרה');
      return;
    }
    setState(() {
      _saving = true;
      _banner = null;
    });
    try {
      final saved = await ref.read(blacklistProvider.notifier).mark(widget.customerId, reason: reason, note: note);
      if (!mounted) return;
      AppToast.show(context, _editing ? 'הסימון עודכן' : 'הלקוח סומן כמושחר', tone: FeedbackTone.success);
      Navigator.of(context).pop(saved);
    } on AppError catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (e.code == 'blacklist_note_required') {
          _noteError = 'כתבו בקצרה מה קרה';
        } else {
          _banner = e.message;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    final other = _reason == BlacklistReason.other;
    final reasons = [for (final r in BlacklistReason.values) (r.label, r)];
    void pick(BlacklistReason? r) => setState(() {
      _reason = r ?? _reason;
      _reasonError = null;
      _noteError = null;
    });
    return SheetFrame(
      title: _editing ? 'עריכת הסימון' : 'סימון כלקוח מושחר',
      footer: SheetActions(
        primaryLabel: _saving ? (desk ? 'שומרים…' : 'שומר…') : (_editing ? 'שמירת שינויים' : 'סימון כמושחר'),
        loading: desk && _saving,
        onPrimary: _saving ? null : _save,
        destructive: !_editing,
        secondaryLabel: 'ביטול',
        onSecondary: _saving ? null : () => Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_banner != null) ...[AppBanner(message: _banner!, tone: FeedbackTone.danger), const SizedBox(height: Space.lg)],
          if (!_editing) ...[
            Text(
              'הלקוח ימשיך לקבל שירות כרגיל, גם מהבוט. הצוות יראה אזהרה בכל מקום שהלקוח מופיע.',
              style: context.under.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: Space.lg),
          ],
          if (desk)
            AppDropdown<BlacklistReason>(label: 'מה קרה?', options: reasons, value: _reason, hint: 'בחרו מה קרה', errorText: _reasonError, onChanged: _saving ? null : pick)
          else ...[
            const SheetLabel('מה קרה?'),
            AppChoice<BlacklistReason>(options: reasons, value: _reason, hint: 'בחרו מה קרה', onChanged: _saving ? null : pick),
            if (_reasonError != null) ...[
              const SizedBox(height: Space.xs),
              Text(_reasonError!, style: AppText.caption.copyWith(color: c.textDanger)),
            ],
          ],
          const SizedBox(height: Space.lg),
          AppTextArea(
            label: other ? 'פרטים' : 'פרטים (לא חובה)',
            hint: switch (_reason) {
              BlacklistReason.noShow => 'למשל: שני תורים בלי הודעה מראש',
              BlacklistReason.abusive => 'למשל: קללות בטלפון אחרי בקשת המקדמה',
              BlacklistReason.unpleasant => 'למשל: ויכוח קולני על המחיר בסטודיו',
              BlacklistReason.other || null => 'כמה מילים על מה שקרה',
            },
            controller: _note,
            maxLength: _noteMax,
            minLines: 2,
            maxLines: 5,
            enabled: !_saving,
            errorText: _noteError,
            onChanged: (_) => _noteError == null ? null : setState(() => _noteError = null),
          ),
        ],
      ),
    );
  }
}
