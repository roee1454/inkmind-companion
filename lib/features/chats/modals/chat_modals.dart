import 'dart:convert' show utf8;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/contacts/vcard.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/platform/device_apis.dart';
import '../../../core/platform/url_opener.dart';
import '../../../core/row_actions.dart' show lastingContext, providersOf;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/modals/blacklist_modals.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../data/chat_models.dart';
import '../../settings/data/customer_bot_models.dart' show BotLevel;
import '../data/chats_repository.dart';
import '../state/bot_draft_state.dart';
import '../logic/chat_format.dart';
import '../logic/thread_view.dart';
import '../state/chats_state.dart';
import '../state/thread_state.dart';
import '../logic/pick/system_files_io.dart' if (dart.library.js_interop) '../logic/pick/system_files_web.dart';
import 'sheet_frame.dart';

// The conversation modals. Sheets: resume bot, template, new conversation, gallery, overflow, bot level, pause.
// Dialogs: block the customer.

ThreadController _thread(WidgetRef ref, String chatId) =>
    ref.read(threadProvider(chatId).notifier);

/// Runs [action] on a conversation, from inside it or from the list. An open one shows that it is busy and loads again.
/// It asks for the app's own providers, because a row that was put away takes its `ref` with it.
Future<String?> runOnChat(ProviderContainer app, String chatId, Future<void> Function(ChatsRepository repo) action) {
  final open = app.exists(threadProvider(chatId)) && app.read(threadProvider(chatId)).hasValue;
  return open ? app.read(threadProvider(chatId).notifier).run(action) : app.read(chatListProvider.notifier).run(action);
}

void _done(BuildContext context, String message) {
  Navigator.of(context).pop(true);
  AppToast.show(context, message);
}

// ───────────── 3. resume the bot ─────────────

Future<bool?> showResumeBotSheet(
  BuildContext context, {
  required ChatSummary chat,
}) => showSheet<bool>(context, (_) => ResumeBotSheet(chat: chat));

class ResumeBotSheet extends ConsumerStatefulWidget {
  const ResumeBotSheet({super.key, required this.chat});
  final ChatSummary chat;
  @override
  ConsumerState<ResumeBotSheet> createState() => _ResumeState();
}

class _ResumeState extends ConsumerState<ResumeBotSheet> {
  bool _now = true;
  bool _busy = false;
  String? _error;

  Future<void> _go(bool windowOpen) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await runOnChat(providersOf(context), widget.chat.id, (r) => r.resume(widget.chat.id, answerNow: windowOpen && _now));
    if (!mounted) return;
    if (err == null) return _done(context, 'השיחה חזרה לבוט');
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final windowOpen = widget.chat.windowOpen(DateTime.now());
    final reason = widget.chat.staffCallReason;
    return SheetFrame(
      title: 'החזרת השיחה לבוט',
      footer: SheetActions(
        primaryLabel: windowOpen && _now ? 'החזרה ומענה עכשיו' : 'החזרה לבוט',
        onPrimary: _busy ? null : () => _go(windowOpen),
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.of(context).pop(false),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null) ...[
            AppBanner(message: _error!, tone: FeedbackTone.danger),
            const SizedBox(height: Space.lg),
          ],
          if (reason != null) ...[
            AppBanner(
              message: 'השיחה עברה לצוות כי: ${staffReasonLabel(reason)}',
            ),
            const SizedBox(height: Space.lg),
          ],
          if (!windowOpen)
            Text(
              'חלון 24 השעות של וואטסאפ נסגר, אז הבוט לא יכול לכתוב ראשון. הוא יענה כשהלקוח יכתוב.',
              style: context.under.copyWith(color: c.textSecondary),
            )
          else
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'שהבוט יענה עכשיו',
                        style: AppText.labelLarge.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        'אחרת הוא ימתין להודעה הבאה של הלקוח.',
                        style: AppText.bodySmall.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                AppSwitch(
                  value: _now,
                  onChanged: (v) => setState(() => _now = v),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ───────────── 4. send an approved template ─────────────

Future<bool?> showSendTemplateSheet(
  BuildContext context, {
  required String chatId,
  required String customerName,
  ChatLanguage language = ChatLanguage.he,
}) => showSheet<bool>(
  context,
  (_) => SendTemplateSheet(
    customerName: customerName,
    language: language,
    send: (ref, template, values) => _thread(ref, chatId).sendTemplate(template, values),
  ),
);

class SendTemplateSheet extends ConsumerStatefulWidget {
  const SendTemplateSheet({
    super.key,
    this.title = 'שליחת תבנית מאושרת',
    this.subtitle,
    this.sendLabel = 'שליחה',
    required this.customerName,
    this.language = ChatLanguage.he,
    required this.send,
  });
  final String title;
  final String? subtitle;
  final String sendLabel;
  final String customerName;
  final ChatLanguage language;

  /// Answers with what went wrong, or null when it was sent.
  final Future<String?> Function(WidgetRef ref, MessageTemplate template, List<String> values) send;
  @override
  ConsumerState<SendTemplateSheet> createState() => _SendTemplateState();
}

class _SendTemplateState extends ConsumerState<SendTemplateSheet> {
  late final Future<List<MessageTemplate>> _templates = ref
      .read(chatsRepositoryProvider)
      .templates(language: widget.language);
  MessageTemplate? _picked;
  List<TextEditingController> _params = [];
  bool _busy = false;
  String? _error;

  /// What is left to fill, and how the message will look.
  final _rest = GlobalKey();

  void _pick(MessageTemplate t) {
    setState(() {
      for (final p in _params) {
        p.dispose();
      }
      _picked = t;
      _params = [
        for (var i = 0; i < t.params.length; i++)
          TextEditingController(
            text: i == 0 ? widget.customerName.split(' ').first : '',
          ),
      ];
    });
    // It stands under a long list: without this the button stays off and nothing says why.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rest = _rest.currentContext;
      if (rest != null) Scrollable.ensureVisible(rest, alignment: 0.1, duration: AppMotion.tab, curve: AppMotion.curve);
    });
  }

  @override
  void dispose() {
    for (final p in _params) {
      p.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await widget.send(ref, _picked!, [for (final p in _params) p.text.trim()]);
    if (!mounted) return;
    if (err == null) return _done(context, 'התבנית נשלחה');
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = _picked;
    final values = [for (final p in _params) p.text.trim()];
    return SheetFrame(
      title: widget.title,
      subtitle: widget.subtitle,
      footer: SheetActions(
        primaryLabel: widget.sendLabel,
        onPrimary: t == null || _busy || values.any((v) => v.isEmpty)
            ? null
            : _send,
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.of(context).pop(false),
      ),
      body: FutureBuilder<List<MessageTemplate>>(
        future: _templates,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done)
            return const AppLoading.part(height: 200);
          if (snap.hasError)
            return AppBanner(
              message: 'לא הצלחנו לטעון את התבניות.',
              tone: FeedbackTone.danger,
            );
          final list = snap.data!;
          if (list.isEmpty)
            return const AppBanner(
              message: 'אין תבניות מאושרות. אפשר לאשר תבניות בהגדרות הוואטסאפ.',
              tone: FeedbackTone.warning,
            );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error != null) ...[
                AppBanner(message: _error!, tone: FeedbackTone.danger),
                const SizedBox(height: Space.lg),
              ],
              const SheetLabel('תבנית'),
              for (final x in list)
                _OptionTile(
                  title: x.displayName,
                  subtitle: x.description,
                  selected: t?.name == x.name,
                  last: x == list.last,
                  onTap: () => _pick(x),
                ),
              if (t != null) ...[
                SizedBox(key: _rest, height: Space.md),
                for (var i = 0; i < t.params.length; i++) ...[
                  AppTextField(
                    label: '${t.params[i]} (משתנה ${i + 1})',
                    controller: _params[i],
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: Space.md),
                ],
                const SheetLabel('תצוגה מקדימה'),
                Container(
                  padding: const EdgeInsets.all(Space.md),
                  decoration: BoxDecoration(
                    color: c.bgAccentSubtle,
                    borderRadius: Radii.circular(Radii.md),
                  ),
                  child: Text(
                    t.render(values),
                    style: AppText.bodyMedium.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.leading,
    required this.last,
  });
  final String title, subtitle;
  final bool selected;

  /// The last of its list: no hairline under it on a computer.
  final bool last;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.onDesk) return AppPickRow(title: title, detail: subtitle, selected: selected, leading: leading, divider: !last, onTap: onTap);
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.md,
      semanticLabel: title,
      builder: (_, _) => Container(
        padding: const EdgeInsets.symmetric(vertical: Space.md),
        decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: c.borderDefault))),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: Space.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.labelLarge.copyWith(color: c.textPrimary),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      subtitle,
                      style: context.meta.copyWith(color: c.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            if (selected) AppGlyphIcon(AppIcons.check, color: c.textBrand),
          ],
        ),
      ),
    );
  }
}

// ───────────── 5. new conversation ─────────────

/// Opens the new-conversation flow. Returns the conversation id to open, or null.
/// [customer] is already chosen when it opens, for a place that knows who the conversation is with.
Future<String?> showNewConversationSheet(BuildContext context, {CustomerLite? customer}) =>
    showSheet<String>(context, (_) => NewConversationSheet(customer: customer));

class NewConversationSheet extends ConsumerStatefulWidget {
  const NewConversationSheet({super.key, this.customer});
  final CustomerLite? customer;
  @override
  ConsumerState<NewConversationSheet> createState() => _NewConversationState();
}

class _NewConversationState extends ConsumerState<NewConversationSheet> {
  int _tab = 0; // 0 existing, 1 new contact
  bool _template = false;
  final _search = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  Future<List<CustomerLite>>? _customers;
  late CustomerLite? _customer = widget.customer;
  Future<List<MessageTemplate>>? _templates;
  MessageTemplate? _picked;
  bool _busy = false;
  String? _error, _phoneError;

  @override
  void initState() {
    super.initState();
    _customers = ref.read(chatsRepositoryProvider).customers();
  }

  @override
  void dispose() {
    _search.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  bool _phoneOk(String s) =>
      RegExp(r'^0?5\d[- ]?\d{7}$|^\+?972[- ]?5\d[- ]?\d{7}$')
          .hasMatch(s.trim());

  /// Fills the name and the phone from the phone's contact list where there is a picker (the iPhone app, Chrome on Android), and from
  /// a shared contact file (.vcf) elsewhere: iOS Safari has no contact picker.
  Future<void> _pickContact() async {
    PickedContact? contact;
    try {
      if (ref.read(deviceApisProvider).canPickContact) {
        contact = await ref.read(deviceApisProvider).pickContact();
      } else {
        final files = await pickSystemFiles(quality: 100);
        if (files.isEmpty) return;
        contact = parseVCard(utf8.decode(files.first.bytes, allowMalformed: true));
        if (contact == null && mounted) setState(() => _error = 'בקובץ אין מספר טלפון. בחרו קובץ איש קשר (vCard).');
      }
    } on Object {
      return;
    }
    if (contact == null || !mounted) return;
    setState(() {
      _error = null;
      _phoneError = null;
      if (contact!.name.isNotEmpty) _name.text = contact.name;
      _phone.text = contact.phone;
    });
  }

  void _next() {
    if (_tab == 0) {
      final cu = _customer;
      if (cu?.chatId != null) return Navigator.of(context).pop(cu!.chatId);
    } else if (!_phoneOk(_phone.text)) {
      return setState(() => _phoneError = 'נא להזין מספר טלפון נייד תקין');
    }
    setState(() {
      _template = true;
      _phoneError = null;
      _templates = ref.read(chatsRepositoryProvider).templates();
    });
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final name = _tab == 0 ? _customer!.name : _name.text.trim();
    try {
      final id = await ref
          .read(chatsRepositoryProvider)
          .startWithTemplate(
            template: _picked!,
            values: [
              name.split(' ').first,
              ...List.filled((_picked!.params.length - 1).clamp(0, 9), ''),
            ].take(_picked!.params.length).toList(),
            customerId: _tab == 0 ? _customer!.id : null,
            phone: _tab == 1 ? _phone.text.trim() : null,
            customerName: _tab == 1 ? name : null,
          );
      await ref.read(chatListProvider.notifier).refresh();
      if (mounted) Navigator.of(context).pop(id);
    } on AppError catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final canNext = _tab == 0
        ? _customer != null
        : _name.text.trim().isNotEmpty && _phone.text.trim().isNotEmpty;
    return SheetFrame(
      title: 'שיחה חדשה',
      footer: SheetActions(
        primaryLabel: _template
            ? 'שליחה ופתיחת שיחה'
            : (_tab == 0 && _customer?.chatId != null
                  ? 'פתיחת השיחה'
                  : 'המשך לבחירת תבנית'),
        onPrimary: _template
            ? (_picked == null || _busy ? null : _send)
            : (canNext ? _next : null),
        secondaryLabel: _template ? 'חזרה' : 'ביטול',
        onSecondary: () => _template
            ? setState(() => _template = false)
            : Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null) ...[
            AppBanner(message: _error!, tone: FeedbackTone.danger),
            const SizedBox(height: Space.lg),
          ],
          if (!_template) ...[
            AppSegmentedControl(
              options: const ['לקוח/ה קיים/ת', 'איש קשר חדש'],
              selectedIndex: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: Space.lg),
            if (_tab == 0) ...[
              AppSearchField(
                autofocus: context.onDesk,
                hint: 'חיפוש לפי שם או טלפון…',
                controller: _search,
                onChanged: (v) => setState(() {}),
              ),
              const SizedBox(height: Space.md),
              FutureBuilder<List<CustomerLite>>(
                future: _customers,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done)
                    return const AppLoading.part(height: 200);
                  if (snap.hasError)
                    return const AppBanner(
                      message: 'לא הצלחנו לטעון את הלקוחות.',
                      tone: FeedbackTone.danger,
                    );
                  final q = _search.text.trim().toLowerCase();
                  final rows = [
                    for (final x in snap.data!)
                      if (q.isEmpty ||
                          x.name.toLowerCase().contains(q) ||
                          x.phone
                              .replaceAll('-', '')
                              .contains(q.replaceAll('-', '')))
                        x,
                  ];
                  // Who it was opened for stands first, so the choice is seen without scrolling to it.
                  final known = rows.indexWhere((x) => x.id == widget.customer?.id);
                  if (known > 0) rows.insert(0, rows.removeAt(known));
                  if (rows.isEmpty)
                    return Padding(
                      padding: const EdgeInsets.all(Space.lg),
                      child: Text(
                        'לא נמצאו לקוחות',
                        style: AppText.bodySmall.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    );
                  return Column(
                    children: [
                      for (final x in rows)
                        _OptionTile(
                          title: x.name,
                          subtitle: x.phone,
                          selected: _customer?.id == x.id,
                          last: x == rows.last,
                          leading: AppAvatar(
                            initials: initialsOf(x.name),
                            colorKey: x.id,
                            size: AvatarSize.small,
                          ),
                          onTap: () => setState(() => _customer = x),
                        ),
                    ],
                  );
                },
              ),
            ] else ...[
              AppButton(
                label: ref.read(deviceApisProvider).canPickContact ? 'בחירה מאנשי הקשר' : 'ייבוא מקובץ איש קשר (vCard)',
                icon: AppIcons.contacts,
                style: AppButtonStyle.secondary,
                expand: true,
                onPressed: _pickContact,
              ),
              const SizedBox(height: Space.md),
              AppTextField(
                label: 'שם מלא של הלקוח/ה *',
                hint: 'למשל: דניאל כהן',
                controller: _name,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: Space.md),
              AppTextField(
                label: 'מספר טלפון (WhatsApp) *',
                hint: '050-000-0000',
                ltr: true,
                keyboardType: TextInputType.phone,
                controller: _phone,
                errorText: _phoneError,
                onChanged: (_) => setState(() => _phoneError = null),
              ),
              const SizedBox(height: Space.md),
              Text(
                'ייווצר כרטיס לקוח/ה עם השם והטלפון, ושם הלקוח/ה ישובץ אוטומטית בתבנית.',
                style: context.meta.copyWith(color: c.textSecondary),
              ),
            ],
          ] else ...[
            Row(
              children: [
                AppAvatar(
                  initials: initialsOf(
                    _tab == 0 ? _customer!.name : _name.text,
                  ),
                  size: AvatarSize.small,
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Text(
                    _tab == 0 ? _customer!.name : _name.text,
                    style: AppText.labelLarge.copyWith(color: c.textPrimary),
                  ),
                ),
                AppButton(
                  label: 'החלפה',
                  style: AppButtonStyle.tertiary,
                  size: AppButtonSize.small,
                  onPressed: () => setState(() => _template = false),
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            const AppBanner(
              message: 'אין חלון 24 שעות פעיל מול הלקוח/ה. ההודעה תישלח כתבנית מאושרת.',
            ),
            const SizedBox(height: Space.lg),
            FutureBuilder<List<MessageTemplate>>(
              future: _templates,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done)
                  return const AppLoading.part(height: 200);
                if (snap.hasError)
                  return const AppBanner(
                    message: 'לא הצלחנו לטעון את התבניות.',
                    tone: FeedbackTone.danger,
                  );
                final list = snap.data!;
                if (list.isEmpty)
                  return const AppBanner(
                    message: 'אין תבניות מאושרות.',
                    tone: FeedbackTone.warning,
                  );
                return Column(
                  children: [
                    for (final t in list)
                      _OptionTile(
                        title: t.displayName,
                        subtitle: t.description,
                        selected: _picked?.name == t.name,
                        last: t == list.last,
                        onTap: () => setState(() => _picked = t),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────── 6. gallery ─────────────

Future<void> showGallerySheet(
  BuildContext context, {
  required List<ChatMessage> messages,
}) => showSheet<void>(
  context,
  (_) => InspirationGallerySheet(messages: messages),
);

class InspirationGallerySheet extends StatefulWidget {
  const InspirationGallerySheet({super.key, required this.messages});
  final List<ChatMessage> messages;
  @override
  State<InspirationGallerySheet> createState() => _GalleryState();
}

class _GalleryState extends State<InspirationGallerySheet> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    final cat = _tab == 0
        ? MediaCategory.inspiration
        : MediaCategory.verification;
    final items = [
      for (final m in widget.messages)
        if (m.isImage && m.mediaCategory == cat) m,
    ];
    return SheetFrame(
      title: 'תמונות מהשיחה',
      body: Column(
        children: [
          AppSegmentedControl(
            options: const ['תמונות השראה', 'אסמכתות'],
            selectedIndex: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: Space.lg),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.xxl),
              child: Text(
                _tab == 0
                    ? 'אין תמונות השראה בשיחה הזאת'
                    : 'אין אסמכתות בשיחה הזאת',
                style: context.under.copyWith(color: c.textSecondary),
              ),
            )
          else
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: desk ? 10 : Space.sm,
              crossAxisSpacing: desk ? 10 : Space.sm,
              children: [
                for (final m in items)
                  Container(
                    decoration: BoxDecoration(
                      color: context.inset,
                      borderRadius: Radii.circular(desk ? Radii.inner : Radii.md),
                      border: desk ? null : Border.all(color: c.borderDefault),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: m.mediaUrl != null && m.mediaUrl!.startsWith('http')
                        ? Image.network(
                            m.mediaUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                AppGlyphIcon(AppIcons.image, color: c.iconSecondary),
                          )
                        : AppGlyphIcon(
                            _tab == 0 ? AppIcons.image : AppIcons.fileText,
                            color: c.iconSecondary,
                            size: 32,
                          ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

// ───────────── 7. overflow menu ─────────────

/// The thread header's "more" menu.
Future<void> showThreadOverflow(
  BuildContext context,
  WidgetRef ref, {
  required ThreadState thread,
}) => showAppActionSheet(context, title: thread.chat.customerName, entries: threadMenu(context, ref, thread: thread));

/// What the "more" menu offers: a sheet on a phone, a menu under its button on a computer.
List<AppMenuEntry> threadMenu(BuildContext context, WidgetRef ref, {required ThreadState thread}) {
  final chat = thread.chat;
  final windowClosed = !chat.windowOpen(DateTime.now());
  return [
      AppMenuEntry(
        label: 'תמונות ומסמכים',
        icon: AppIcons.image,
        onSelected: () => showGallerySheet(context, messages: thread.messages),
      ),
      if (windowClosed)
        AppMenuEntry(
          label: 'שליחת תבנית מאושרת',
          icon: AppIcons.mail,
          onSelected: () => showSendTemplateSheet(
            context,
            chatId: chat.id,
            customerName: chat.customerName,
            language: chat.language,
          ),
        ),
      AppMenuEntry(
        label: 'פתיחה בוואטסאפ',
        icon: AppIcons.link,
        onSelected: () => ref
            .read(urlOpenerProvider)
            .open(
              Uri.parse(
                'https://wa.me/${chat.customerPhone.replaceAll(RegExp(r'[^0-9]'), '').replaceFirst(RegExp(r'^0'), '972')}',
              ),
            ),
      ),
      AppMenuEntry(
        label: 'רמת הבוט בשיחה',
        icon: AppIcons.bot,
        onSelected: () => showBotLevelSheet(
          context,
          ref,
          chatId: chat.id,
          current: chat.botLevelOverride,
        ),
      ),
      AppMenuEntry(
        label: 'שפת הבוט בשיחה',
        icon: AppIcons.chat,
        onSelected: () => showChatLanguageSheet(
          context,
          ref,
          chatId: chat.id,
          current: chat.language,
        ),
      ),
      if (!chat.blocked)
        AppMenuEntry(
          label: chat.paused ? 'שינוי זמן ההשהיה' : 'השהיית הבוט',
          icon: AppIcons.clock,
          onSelected: () => showPauseBotSheet(context, chatId: chat.id),
        ),
      if (chat.customerBlacklisted || ref.read(blacklistOfProvider(chat.customerId)) != null)
        AppMenuEntry(
          label: 'לקוח מושחר: פרטים והסרה',
          icon: AppIcons.warning,
          onSelected: () => showBlacklistDetails(context, ref, customerId: chat.customerId, customerName: chat.customerName),
        )
      else
        AppMenuEntry(
          label: 'סימון כלקוח מושחר',
          icon: AppIcons.warning,
          onSelected: () => showBlacklistSheet(context, customerId: chat.customerId),
        ),
      if (chat.blocked)
        AppMenuEntry(
          label: 'ביטול חסימת הלקוח',
          icon: AppIcons.user,
          onSelected: () => unblockCustomer(context, chatId: chat.id),
        )
      else
        AppMenuEntry(
          label: 'חסימת הלקוח',
          icon: AppIcons.userBlock,
          danger: true,
          onSelected: () => confirmBlockCustomer(context, chatId: chat.id),
        ),
  ];
}

// ───────────── 7b. the bot's level in this conversation ─────────────

const _levelFollowStudio = 'studio';

/// How free the new bot engine is in this one conversation: as the studio set it, or off, supervised, free. The sheet
/// marks the level the conversation has now (`botLevelOverride`; none means the studio's).
Future<void> showBotLevelSheet(
  BuildContext context,
  WidgetRef ref, {
  required String chatId,
  BotLevel? current,
}) async {
  // A choice made in this session is newer than the conversation the screen loaded.
  final known = ref.read(botLevelChoiceProvider);
  final selected =
      (known.containsKey(chatId) ? known[chatId] : current)?.wire ??
      _levelFollowStudio;
  final picked = await showAppOptionsSheet<String>(
    context,
    title: 'רמת הבוט בשיחה הזאת',
    selected: selected,
    options: const [
      AppOption(_levelFollowStudio, 'לפי הגדרת הסטודיו'),
      AppOption('off', 'כבוי', detail: 'הצוות עונה'),
      AppOption('supervised', 'בפיקוח', detail: 'הבוט מכין טיוטה והצוות שולח'),
      AppOption('free', 'חופשי', detail: 'הבוט שולח בעצמו'),
    ],
  );
  if (picked == null || !context.mounted) return;
  final level = picked == _levelFollowStudio
      ? null
      : BotLevel.values.firstWhere((l) => l.wire == picked);
  final err = await ref
      .read(botLevelChoiceProvider.notifier)
      .set(chatId, level);
  if (!context.mounted) return;
  AppToast.show(
    context,
    err ??
        (level == null
            ? 'השיחה חזרה לרמה של הסטודיו'
            : 'רמת הבוט בשיחה עודכנה'),
    tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
  );
}

/// The language the bot writes to this customer in. It follows the customer's messages, so a later message in the
/// other language changes it again.
Future<void> showChatLanguageSheet(
  BuildContext context,
  WidgetRef ref, {
  required String chatId,
  required ChatLanguage current,
}) async {
  final known = ref.read(chatLanguageChoiceProvider)[chatId];
  final picked = await showAppOptionsSheet<String>(
    context,
    title: 'באיזו שפה הבוט כותב ללקוח',
    selected: (known ?? current).wire,
    options: [for (final l in ChatLanguage.values) AppOption(l.wire, l.label)],
  );
  if (picked == null || !context.mounted) return;
  final language = ChatLanguage.values.firstWhere((l) => l.wire == picked);
  final err = await ref
      .read(chatLanguageChoiceProvider.notifier)
      .set(chatId, language);
  if (!context.mounted) return;
  AppToast.show(
    context,
    err ??
        'הבוט יכתוב בשיחה הזאת ב${language == ChatLanguage.en ? 'אנגלית' : 'עברית'}',
    tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
  );
}

// ───────────── 8. pause the bot, block the customer ─────────────

/// How long to pause the bot in this conversation: a few fixed lengths, counted from now.
Future<void> showPauseBotSheet(
  BuildContext context, {
  required String chatId,
}) async {
  final picked = await showAppOptionsSheet<String>(
    context,
    title: 'השהיית הבוט בשיחה',
    options: const [
      AppOption('3h', 'לשלוש שעות'),
      AppOption('tomorrow', 'עד מחר ב־10:00'),
      AppOption('3d', 'לשלושה ימים'),
      AppOption('week', 'לשבוע'),
    ],
  );
  if (picked == null || !context.mounted) return;
  final until = pauseUntil(picked, DateTime.now());
  final err = await runOnChat(providersOf(context), chatId, (r) => r.pause(chatId, until));
  if (!context.mounted) return;
  AppToast.show(
    context,
    err ?? 'הבוט מושהה ${pausedUntilLabel(until)}',
    tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
  );
}

/// When a pause picked in [showPauseBotSheet] ends.
DateTime pauseUntil(String choice, DateTime now) => switch (choice) {
  '3h' => now.add(const Duration(hours: 3)),
  'tomorrow' => DateTime(now.year, now.month, now.day + 1, 10),
  '3d' => now.add(const Duration(days: 3)),
  _ => now.add(const Duration(days: 7)),
};

Future<void> confirmBlockCustomer(
  BuildContext context, {
  required String chatId,
}) => _confirmThen(
  context,
  chatId,
  title: 'לחסום את הלקוח?',
  body: 'ההודעות שלו יישמרו, אבל הבוט לא יענה, לא יישלחו לו תזכורות ולא תקבלו התראות. אפשר לבטל את החסימה בכל רגע.',
  confirm: 'חסימה',
  destructive: true,
  action: (r) => r.block(chatId),
  ok: 'הלקוח נחסם',
);

Future<void> unblockCustomer(
  BuildContext context, {
  required String chatId,
}) async {
  final page = lastingContext(context);
  final err = await runOnChat(providersOf(context), chatId, (r) => r.unblock(chatId));
  if (!page.mounted) return;
  AppToast.show(
    page,
    err ?? 'החסימה בוטלה, הבוט יענה מההודעה הבאה',
    tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
  );
}

/// Runs [action] after the user confirms the dialog, then toasts the result.
Future<void> _confirmThen(
  BuildContext context,
  String chatId, {
  required String title,
  required String body,
  required String confirm,
  bool destructive = false,
  required Future<void> Function(ChatsRepository) action,
  required String ok,
}) async {
  final yes = await showAppDialog(
    context,
    title: title,
    body: body,
    confirmLabel: confirm,
    cancelLabel: AppMotion.isWide(context) ? 'ביטול' : 'חזרה',
    destructive: destructive,
  );
  if (yes != true || !context.mounted) return;
  final page = lastingContext(context);
  final err = await runOnChat(providersOf(context), chatId, action);
  if (page.mounted)
    AppToast.show(
      page,
      err ?? ok,
      tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
    );
}

// ───────────── 5. why the bot called the staff ─────────────

Future<void> showStaffReasonSheet(BuildContext context, StaffReason reason) =>
    showSheet<void>(context, (_) => StaffReasonSheet(reason: reason));

/// Says why the bot handed the conversation over: what kind of case it is, what the bot wrote, what the customer said.
class StaffReasonSheet extends StatelessWidget {
  const StaffReasonSheet({super.key, required this.reason});
  final StaffReason reason;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    Widget section(String label, String text, {bool quote = false}) => Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetLabel(label),
          if (quote)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Space.md),
              decoration: BoxDecoration(
                color: c.bgSurface,
                borderRadius: Radii.circular(Radii.md),
                border: Border.all(color: c.borderDefault),
              ),
              child: Text(
                text,
                style: AppText.bodyMedium.copyWith(color: c.textPrimary),
              ),
            )
          else
            Text(
              text,
              style: AppText.bodyMedium.copyWith(color: c.textSecondary),
            ),
        ],
      ),
    );

    return SheetFrame(
      title: reason.label,
      // On a computer closing is not the one thing to do here, so it is not the filled button.
      footer: desk
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(label: 'סגירה', style: AppButtonStyle.secondary, onPressed: () => Navigator.of(context).pop()),
            )
          : SheetActions(
              primaryLabel: 'סגירה',
              onPrimary: () => Navigator.of(context).pop(),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          section('מה זה אומר', reason.explanation),
          if (reason.botNote != null || !context.onPhone) section('מה הבוט כתב לצוות', reason.botNote ?? 'הבוט לא הוסיף הסבר.'),
          if (reason.lastCustomerMessage != null && desk)
            QuotedText(label: 'ההודעה האחרונה של הלקוח', text: reason.lastCustomerMessage!)
          else if (reason.lastCustomerMessage != null)
            section(
              'ההודעה האחרונה של הלקוח',
              reason.lastCustomerMessage!,
              quote: true,
            ),
        ],
      ),
    );
  }
}
