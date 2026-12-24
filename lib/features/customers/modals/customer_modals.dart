import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/modals/sheet_frame.dart';
import '../data/customer_models.dart';
import '../logic/customer_format.dart';
import '../state/customers_state.dart';

/// Opens the add / edit sheet. Resolves to the saved customer, or null when it was closed.
Future<Customer?> showCustomerFormSheet(BuildContext context, {Customer? customer}) =>
    showSheet<Customer>(context, (_) => CustomerFormSheet(customer: customer), dialogWidth: 480);

/// Sorting of the list.
Future<void> showCustomerSortSheet(BuildContext context, WidgetRef ref) async {
  final picked = await showAppOptionsSheet<CustomerSort>(
    context,
    title: 'מיון',
    selected: ref.read(customerSortProvider),
    options: [for (final s in CustomerSort.values) AppOption(s, s.label)],
  );
  if (picked != null) ref.read(customerSortProvider.notifier).set(picked);
}

/// Add a customer, or edit one. Only the phone is required; a phone that already belongs to someone is `phone_taken`.
class CustomerFormSheet extends ConsumerStatefulWidget {
  const CustomerFormSheet({super.key, this.customer});

  /// Null to add a new customer.
  final Customer? customer;

  @override
  ConsumerState<CustomerFormSheet> createState() => _CustomerFormSheetState();
}

class _CustomerFormSheetState extends ConsumerState<CustomerFormSheet> {
  late final _phone = TextEditingController(text: widget.customer == null ? '' : phoneDisplay(widget.customer!.phone));
  late final _name = TextEditingController(text: widget.customer?.name ?? '');
  late final _email = TextEditingController(text: widget.customer?.email ?? '');
  late String _source = widget.customer?.source?.trim() ?? '';
  late bool _vip = widget.customer?.isVip ?? false;

  String? _phoneError;
  String? _banner;
  bool _saving = false;

  bool get _editing => widget.customer != null;

  @override
  void dispose() {
    _phone.dispose();
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_phone.text.trim().isEmpty) {
      setState(() => _phoneError = 'נא להזין מספר טלפון');
      return;
    }
    setState(() {
      _saving = true;
      _phoneError = null;
      _banner = null;
    });
    final draft = CustomerDraft(phone: _phone.text, name: _name.text, email: _email.text, source: _source, isVip: _vip);
    final list = ref.read(customerListProvider.notifier);
    try {
      final saved = _editing ? await list.edit(widget.customer!.id, draft) : await list.create(draft);
      if (mounted) Navigator.of(context).pop(saved);
    } on AppError catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (e.code == 'phone_taken') {
          _phoneError = 'כבר יש לקוח עם המספר הזה';
        } else if (e.fields['phone'] != null) {
          _phoneError = e.fields['phone'];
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
    final sources = [
      for (final e in sourceLabels.entries) (e.key, e.value),
      // A source typed elsewhere stays selectable, so editing never drops it.
      if (_source.isNotEmpty && !sourceLabels.containsKey(_source.toLowerCase())) (_source, _source),
    ];
    final sourceOptions = [
      for (final s in sources)
        // The menu already opens with "not known": the server's own `unknown` beside it would be the same words twice.
        if (!desk || s.$1 != 'unknown' || _source.toLowerCase() == 'unknown') (s.$2, s.$1.toLowerCase()),
    ];
    final source = _source.isEmpty ? null : _source.toLowerCase();
    void pickSource(String? v) => setState(() {
      if (v == null) {
        _source = '';
        return;
      }
      for (final s in sources) {
        if (s.$1.toLowerCase() == v) _source = s.$1;
      }
    });
    return SheetFrame(
      title: _editing ? 'עריכת לקוח' : 'לקוח חדש',
      footer: SheetActions(
        primaryLabel: _saving ? (desk ? 'שומרים…' : 'שומר…') : (_editing ? 'שמירת שינויים' : 'הוספת לקוח'),
        loading: desk && _saving,
        onPrimary: _saving ? null : _save,
        secondaryLabel: 'ביטול',
        onSecondary: _saving ? null : () => Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_banner != null) ...[AppBanner(message: _banner!, tone: FeedbackTone.danger), const SizedBox(height: Space.lg)],
          AppPhoneField(
            controller: _phone,
            errorText: _phoneError,
            enabled: !_saving,
            // On a phone the keyboard would cover the form before it was read.
            autofocus: desk && !_editing,
            onChanged: (_) => _phoneError == null ? null : setState(() => _phoneError = null),
          ),
          const SizedBox(height: Space.lg),
          AppTextField(label: 'שם', hint: 'שם הלקוח', controller: _name, leadingIcon: desk ? null : AppIcons.user, enabled: !_saving, textInputAction: TextInputAction.next),
          const SizedBox(height: Space.lg),
          AppTextField(
            label: 'אימייל',
            hint: 'name@example.com',
            controller: _email,
            leadingIcon: desk ? null : AppIcons.mail,
            keyboardType: TextInputType.emailAddress,
            ltr: true,
            enabled: !_saving,
          ),
          const SizedBox(height: Space.lg),
          if (desk)
            AppDropdown<String>(label: 'מקור', options: sourceOptions, value: source, noneLabel: 'לא ידוע', onChanged: _saving ? null : pickSource)
          else ...[
            const SheetLabel('מקור'),
            AppChoice<String>(options: sourceOptions, value: source, noneLabel: 'לא ידוע', hint: 'מאיפה הגיע הלקוח', onChanged: _saving ? null : pickSource),
          ],
          const SizedBox(height: Space.lg),
          Container(
            padding: desk || context.onPhone ? EdgeInsets.zero : const EdgeInsets.all(Space.md),
            decoration: desk || context.onPhone ? null : BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(Radii.md)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('לקוח VIP', style: (context.onPhone ? AppText.labelLarge : AppText.labelMedium).copyWith(color: c.textPrimary)),
                      if (!context.onPhone) Text('יסומן בכוכב ברשימה ובכרטיס', style: context.meta.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                AppSwitch(value: _vip, onChanged: _saving ? null : (v) => setState(() => _vip = v), semanticLabel: 'לקוח VIP'),
              ],
            ),
          ),
          if (!_editing) ...[
            const SizedBox(height: Space.lg),
            if (!context.onPhone) Text('הלקוח לא יקבל הודעה. אפשר לפתוח איתו שיחה אחרי ההוספה.', style: context.meta.copyWith(color: c.textSecondary)),
          ],
        ],
      ),
    );
  }
}
