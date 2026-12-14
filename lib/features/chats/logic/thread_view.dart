import '../data/chat_models.dart';
import '../../../ui/ui.dart';

/// What a button of the thread's action panel does. The screen maps each to its modal or call.
enum PanelAction {
  sendPriceQuote,
  sendSketchApproval,
  reviewReceipt,
  confirmDeposit,
  requestClearReceipt,
  confirmCancellation,
  chooseOtherSlot,
  chooseOtherTemplate,
  takeOver,
  retryBot,
  openSettings,
  checkConnection,
  talkToCustomer,
  reviewChat,
  scheduleTattoo,
}

class PanelButton {
  const PanelButton(this.label, this.action);
  final String label;
  final PanelAction action;
}

/// The "what needs you" card above the composer.
class ThreadPanel {
  const ThreadPanel({
    required this.title,
    this.description = '',
    this.primary,
    this.secondary,
    this.reason,
  });
  final String title;
  final String description;
  final PanelButton? primary;
  final PanelButton? secondary;

  /// Set when the bot called the staff: the card then offers a button that opens the reason sheet.
  final StaffReason? reason;
}

/// Why the bot handed the conversation over, for the reason sheet.
class StaffReason {
  const StaffReason({
    required this.label,
    required this.explanation,
    this.botNote,
    this.lastCustomerMessage,
  });

  /// The reason's name, as in the inbox.
  final String label;

  /// What this kind of handover means and what to do about it; the same for every conversation with this reason.
  final String explanation;

  /// What the bot wrote to the staff about this conversation; null when it wrote nothing.
  final String? botNote;

  /// The customer's last message, the thing the bot could not handle.
  final String? lastCustomerMessage;
}

/// How the bottom of the thread looks.
enum ThreadFooter {
  /// The bot is answering; the staff can take over.
  botActive,

  /// The staff is answering: take-over bar (hand back) plus the composer.
  composer,

  /// Cannot write; [ThreadView.footerHint] says why.
  disabled,
}

/// Everything the thread screen shows that is not the messages themselves.
class ThreadView {
  const ThreadView({
    required this.statusLabel,
    required this.tone,
    required this.footer,
    this.footerHint = 'כתבו הודעה…',
    this.banner,
    this.bannerTone = FeedbackTone.danger,
    this.panel,
    this.typing,
  });

  final String statusLabel;
  final StatusTone tone;
  final ThreadFooter footer;
  final String footerHint;
  final String? banner;
  final FeedbackTone bannerTone;
  final ThreadPanel? panel;

  /// Someone is typing: the bot while it prepares an answer.
  final MessageSender? typing;
}

/// Problems that are not in the conversation data: a failed upload, a rejected template, the WhatsApp link.
class ThreadProblems {
  const ThreadProblems({
    this.uploadError,
    this.templateRejected = false,
    this.whatsappDown = false,
  });
  final String? uploadError;
  final bool templateRejected;
  final bool whatsappDown;
  static const none = ThreadProblems();
}

(String, StatusTone) _stateLabel(ChatState s) => switch (s) {
  ChatState.newLead => ('ליד חדש', StatusTone.info),
  ChatState.collectingInfo => ('איסוף פרטים', StatusTone.info),
  ChatState.wantsToBook => ('בירור מסלול', StatusTone.info),
  ChatState.awaitPriceOffer => ('ממתין לתמחור', StatusTone.warning),
  ChatState.awaitPayment => ('ממתין למקדמה', StatusTone.warning),
  ChatState.awaitHealthNotice => ('הצהרת בריאות', StatusTone.warning),
  ChatState.awaitFinalConfirmation => ('אישור סופי', StatusTone.info),
  ChatState.awaitingAppointment => ('נקבע תור', StatusTone.success),
  ChatState.waitlist => ('רשימת המתנה', StatusTone.neutral),
  ChatState.projectInProgress => ('באמצע פרויקט', StatusTone.info),
  ChatState.awaitNpsScore => ('משוב ודירוג', StatusTone.info),
  ChatState.completed => ('סגור / הושלם', StatusTone.neutral),
};

/// Why the bot handed the conversation to the staff, in words. Codes are the server's (`staff-attention.rules.ts`),
/// plus the older names the app used before.
String staffReasonLabel(String? reason) => switch (reason) {
  'price_offering' => 'הצעת מחיר',
  'receipt_verification' => 'אימות תשלום',
  'consultation_alert' => 'נדרש ייעוץ',
  'slot_conflict' => 'התנגשות תורים',
  'cancel_request' => 'בקשת ביטול',
  'reschedule_request' => 'בקשת שינוי מועד',
  'artist_assignment' => 'שיבוץ אמן',
  'touch_up_request' => 'בקשת תיקון',
  'complaint' => 'תלונה',
  'unhandled_query' => 'שאלה ללא מענה',
  'security_alert' => 'התראת אבטחה',
  'no_show' => 'לא הגיע לתור',
  'system_model_error' || 'ai_error' => 'תקלת מודל AI',
  'system_whatsapp_error' || 'whatsapp_error' => 'תקלת וואטסאפ',
  'system_database_error' => 'תקלת מערכת',
  _ => 'נדרשת התערבות',
};

/// What a handover for this reason means and what to do about it, for the reason sheet.
String staffReasonExplanation(String? reason) => switch (reason) {
  'price_offering' => 'הלקוח סיים למסור פרטים ומחכה להצעת מחיר או לאישור פגישת סקיצה. הבוט לא קובע מחירים בעצמו.',
  'receipt_verification' => 'הלקוח שלח קבלה או כתב ששילם. הבוט לא מאשר מקדמה בעצמו, ורק אתם יכולים לאמת את התשלום.',
  'consultation_alert' => 'מקרה שדורש שיקול דעת של איש צוות: עניין רפואי או בריאותי, גיל הלקוח, או בקשה חריגה. הבוט לא החליט לבד ולא נתן ייעוץ. קראו את ההודעה האחרונה לפני שתענו.',
  'slot_conflict' => 'המועד שנבחר כבר תפוס ביומן. צריך לבחור מועד חלופי.',
  'cancel_request' => 'הלקוח ביקש לבטל תור שכבר אושר. ביטול של תור מאושר בהתראה קצרה או עם מקדמה מחכה להחלטה שלכם.',
  'reschedule_request' =>
    'הלקוח ביקש להזיז תור קיים. הבוט לא מזיז תורים מאושרים בעצמו.',
  'artist_assignment' =>
    'הלקוח צריך שיבוץ אמן לתור, והבוט לא יכול להחליט את זה.',
  'touch_up_request' => 'הלקוח ביקש תיקון או טאץ\'-אפ לקעקוע קיים, ומדיניות הסטודיו לא מכסה את המקרה.',
  'complaint' => 'הלקוח לא מרוצה או נתן ציון נמוך. כדאי שאדם יענה ולא הבוט.',
  'unhandled_query' => 'הלקוח שאל משהו שאין לבוט עליו תשובה מהסטודיו, או שהבוט לא הצליח לטפל בבקשה.',
  'security_alert' => 'הבוט זיהה ניסיון חשוד בשיחה, למשל הוראות שנועדו לשנות את התנהגותו. הבוט הושהה עד שתבדקו.',
  'no_show' => 'הלקוח לא הגיע לתור שנקבע.',
  'system_model_error' || 'ai_error' => 'קריאה למודל ה-AI נכשלה, והבוט לא ענה ללקוח. הלקוח קיבל הודעה שמישהו יחזור אליו.',
  'system_whatsapp_error' ||
  'whatsapp_error' => 'שליחת הודעה בוואטסאפ נכשלה. בדקו את החיבור בהגדרות.',
  'system_database_error' => 'הייתה תקלה פנימית בטיפול בהודעה, והבוט לא ענה. הלקוח קיבל הודעה שמישהו יחזור אליו.',
  _ => 'הבוט ביקש שמישהו מהצוות ייקח את השיחה.',
};

String _money(int v) => '₪$v';

String _range(AppointmentBrief? a) {
  if (a?.priceMin == null || a?.priceMax == null) return '';
  return '${_money(a!.priceMin!)}–${_money(a.priceMax!)}';
}

String _apptLine(AppointmentBrief? a, {bool price = false}) {
  if (a == null) return '';
  final parts = [
    a.when,
    if (a.staffName != null) a.staffName!,
    if (price && _range(a).isNotEmpty) _range(a),
  ];
  return parts.join(' · ');
}

/// The card for a state that needs the staff's input: a price to send, a receipt to check, a customer to wait for.
ThreadPanel? statePanel(
  ChatSummary chat,
  AppointmentBrief? appointment,
) => switch (chat.state) {
  ChatState.awaitPriceOffer => ThreadPanel(
    title: 'הלקוח מחכה להצעת מחיר',
    description: appointment == null
        ? ''
        : '${_apptLine(appointment)}${appointment.description == null ? '' : ' · ${appointment.description}'}',
    primary: PanelButton(
      appointment?.isSketch == true ? 'אישור פגישת סקיצה' : 'שליחת הצעת מחיר',
      appointment?.isSketch == true
          ? PanelAction.sendSketchApproval
          : PanelAction.sendPriceQuote,
    ),
  ),
  ChatState.awaitPayment
      when appointment?.hasReceipt == true &&
          appointment?.depositPaid != true =>
    ThreadPanel(
      title: 'קבלה התקבלה, מקדמה ${_money(appointment!.deposit ?? 0)}',
      description: _apptLine(appointment, price: true),
      primary: const PanelButton('אישור מקדמה', PanelAction.reviewReceipt),
      secondary: const PanelButton(
        'בקשת קבלה ברורה',
        PanelAction.requestClearReceipt,
      ),
    ),
  ChatState.awaitPayment => ThreadPanel(
    title: 'ממתינים לקבלה מהלקוח',
    description:
        '${appointment?.deposit == null ? '' : 'מקדמה ${_money(appointment!.deposit!)} · '}${_apptLine(appointment)}'
            .trim(),
    secondary: const PanelButton(
      'אישור מקדמה ללא קבלה',
      PanelAction.confirmDeposit,
    ),
  ),
  ChatState.awaitHealthNotice => const ThreadPanel(
    title: 'ממתינים להצהרת בריאות מהלקוח',
    description: 'הבוט ממשיך לעקוב. אפשר לכתוב ללקוח בכל רגע.',
  ),
  ChatState.awaitFinalConfirmation => ThreadPanel(
    title: 'ממתינים לאישור סופי מהלקוח',
    description: _apptLine(appointment),
  ),
  _ => null,
};

/// The card for a conversation the bot handed over. The reason decides the text and the buttons, whatever the
/// conversation state is: a medical question never offers a price quote. Every card says why, in a sheet.
ThreadPanel staffReasonPanel({
  required ChatSummary chat,
  required AppointmentBrief? appointment,
  String? lastCustomerMessage,
}) {
  final reason = chat.staffCallReason;
  final label = staffReasonLabel(reason);
  final why = StaffReason(
    label: label,
    explanation: staffReasonExplanation(reason),
    botNote: chat.staffCallDetails,
    lastCustomerMessage: lastCustomerMessage,
  );
  const answer = PanelButton('מענה ללקוח', PanelAction.talkToCustomer);
  ThreadPanel card({
    String? title,
    String description = '',
    PanelButton? primary = answer,
    PanelButton? secondary,
  }) => ThreadPanel(
    title: title ?? label,
    description: description,
    primary: primary,
    secondary: secondary,
    reason: why,
  );

  return switch (reason) {
    'price_offering' => switch (statePanel(chat, appointment)) {
      final p?
          when chat.state == ChatState.awaitPriceOffer && appointment != null =>
        ThreadPanel(
          title: p.title,
          description: p.description,
          primary: p.primary,
          secondary: const PanelButton(
            'מענה ללקוח',
            PanelAction.talkToCustomer,
          ),
          reason: why,
        ),
      _ => card(
        title: 'הלקוח מחכה להצעת מחיר',
        description: 'אין תור פעיל בשיחה. כתבו ללקוח כדי להשלים את הפרטים.',
      ),
    },
    'receipt_verification' => switch (statePanel(chat, appointment)) {
      final p?
          when chat.state == ChatState.awaitPayment &&
              appointment?.hasReceipt == true &&
              appointment?.depositPaid != true =>
        ThreadPanel(
          title: p.title,
          description: p.description,
          primary: p.primary,
          secondary: p.secondary,
          reason: why,
        ),
      _ => card(
        title: 'אימות תשלום',
        description: 'הלקוח כתב ששילם, אבל אין קבלה בשיחה.',
        secondary: const PanelButton(
          'אישור מקדמה ללא קבלה',
          PanelAction.confirmDeposit,
        ),
      ),
    },
    'slot_conflict' => card(
      description: 'יש כבר תור באותו מועד. בחרו מועד חלופי.',
      primary: const PanelButton(
        'בחירת מועד חלופי',
        PanelAction.chooseOtherSlot,
      ),
      secondary: answer,
    ),
    'cancel_request' => card(
      title: 'הלקוח ביקש לבטל',
      description: _apptLine(appointment),
      primary: const PanelButton(
        'אישור ביטול',
        PanelAction.confirmCancellation,
      ),
      secondary: answer,
    ),
    'reschedule_request' => card(
      title: 'הלקוח ביקש לשנות מועד',
      description: _apptLine(appointment),
      primary: const PanelButton('תיאום מועד חדש', PanelAction.talkToCustomer),
    ),
    'artist_assignment' => card(description: 'הלקוח צריך שיבוץ אמן לתור.'),
    'touch_up_request' => card(
      description: 'הלקוח ביקש תיקון או טאץ\'-אפ לקעקוע קיים.',
    ),
    'complaint' => card(description: 'הלקוח לא מרוצה. כדאי שאדם יענה.'),
    'unhandled_query' => card(
      description: 'הלקוח שאל שאלה שהבוט לא יכול לענות עליה.',
    ),
    'consultation_alert' => card(
      description: 'הלקוח העלה עניין שדורש שיקול דעת של איש צוות: בריאות, גיל או בקשה חריגה. הבוט לא ענה לבד.',
    ),
    'no_show' => card(
      description: 'הלקוח לא הגיע לתור שנקבע.',
      primary: const PanelButton('כתיבה ללקוח', PanelAction.talkToCustomer),
    ),
    'security_alert' => card(
      description: 'זוהתה בקשה חשודה בשיחה. הבוט הושהה עד לבדיקה.',
      primary: const PanelButton('בדיקת השיחה', PanelAction.reviewChat),
      secondary: const PanelButton('חסימת לקוח', PanelAction.talkToCustomer),
    ),
    'system_model_error' || 'ai_error' => card(
      description: 'הבוט לא הצליח לענות והפסיק לטפל בשיחה. אפשר לענות ידנית.',
      primary: const PanelButton('קחו את השיחה', PanelAction.takeOver),
      secondary: const PanelButton('ניסיון חוזר לבוט', PanelAction.retryBot),
    ),
    'system_database_error' => card(
      description: 'הייתה תקלה פנימית והבוט לא ענה. אפשר לענות ידנית.',
      primary: const PanelButton('קחו את השיחה', PanelAction.takeOver),
      secondary: const PanelButton('ניסיון חוזר לבוט', PanelAction.retryBot),
    ),
    'system_whatsapp_error' || 'whatsapp_error' => card(
      description: 'הודעות לא נשלחות כרגע. בדקו את החיבור לוואטסאפ בהגדרות.',
      primary: const PanelButton('בדיקת חיבור', PanelAction.checkConnection),
      secondary: const PanelButton('פתיחת הגדרות', PanelAction.openSettings),
    ),
    _ => card(
      title: 'נדרשת התערבות',
      description: 'הבוט מבקש שמישהו מהצוות ייקח את השיחה.',
    ),
  };
}

/// Works out what the thread shows from the conversation, its appointment and what went wrong.
ThreadView deriveThreadView({
  required ChatSummary chat,
  required AppointmentBrief? appointment,
  required List<ChatMessage> messages,
  required DateTime now,
  ThreadProblems problems = ThreadProblems.none,
}) {
  var (label, tone) = _stateLabel(chat.state);
  final windowOpen = chat.windowOpen(now);
  final lastStaff = messages
      .where((m) => m.sender == MessageSender.staff)
      .lastOrNull;
  final lastFailed =
      lastStaff?.failed == true &&
      messages.isNotEmpty &&
      messages.last == lastStaff;

  ThreadPanel? panel;
  String? banner;
  var bannerTone = FeedbackTone.danger;

  // 1. The bot called for a person: the reason decides the card.
  if (chat.needsStaff) {
    tone = StatusTone.danger;
    final reason = chat.staffCallReason;
    label = staffReasonLabel(reason);
    panel = staffReasonPanel(
      chat: chat,
      appointment: appointment,
      lastCustomerMessage: messages
          .where(
            (m) => m.sender == MessageSender.client && m.body.trim().isNotEmpty,
          )
          .lastOrNull
          ?.body,
    );
  } else if (chat.status == ChatStatus.staffHandling) {
    label =
        chat.state == ChatState.awaitPriceOffer ||
            chat.state == ChatState.awaitPayment
        ? label
        : 'צוות מטפל';
    if (label == 'צוות מטפל') tone = StatusTone.info;
  }

  // 2. A state that needs the staff's input even when nobody called.
  panel ??= statePanel(chat, appointment);

  // 3. Failures worth a banner.
  if (problems.uploadError != null) {
    banner = problems.uploadError;
  } else if (lastFailed) {
    banner = 'ההודעה האחרונה לא נשלחה. נסו שוב.';
  }
  if (!windowOpen && chat.status != ChatStatus.closed) {
    banner ??= problems.templateRejected
        ? 'החלון נסגר, והתבנית נדחתה על ידי וואטסאפ.'
        : 'חלון 24 השעות נסגר. אפשר לשלוח רק תבנית.';
    bannerTone = FeedbackTone.warning;
    if (problems.templateRejected) {
      bannerTone = FeedbackTone.danger;
      panel = const ThreadPanel(
        title: 'שליחת התבנית נכשלה',
        description:
            'וואטסאפ דחתה את התבנית. בחרו תבנית אחרת או המתינו לתשובת הלקוח.',
        primary: PanelButton(
          'בחירת תבנית אחרת',
          PanelAction.chooseOtherTemplate,
        ),
      );
    }
  }
  if (problems.whatsappDown) {
    tone = StatusTone.danger;
    label = 'תקלת וואטסאפ';
    panel = const ThreadPanel(
      title: 'תקלת וואטסאפ',
      description: 'הודעות לא נשלחות כרגע. בדקו את החיבור לוואטסאפ בהגדרות.',
      primary: PanelButton('בדיקת חיבור', PanelAction.checkConnection),
      secondary: PanelButton('פתיחת הגדרות', PanelAction.openSettings),
    );
  }

  // 4. The footer.
  final ThreadFooter footer;
  var hint = 'כתבו הודעה…';
  if (chat.status == ChatStatus.closed) {
    footer = ThreadFooter.disabled;
    hint = 'השיחה סגורה';
  } else if (problems.whatsappDown) {
    footer = ThreadFooter.disabled;
    hint = 'השליחה מושהית עד שהחיבור יחזור';
  } else if (!windowOpen) {
    footer = ThreadFooter.disabled;
    hint = 'החלון סגור';
  } else if (chat.botActive) {
    footer = ThreadFooter.botActive;
  } else {
    footer = ThreadFooter.composer;
  }

  return ThreadView(
    statusLabel: label,
    tone: tone,
    footer: footer,
    footerHint: hint,
    banner: banner,
    bannerTone: bannerTone,
    panel: panel,
    typing: chat.botTurnPhase == BotTurnPhase.typing ? MessageSender.bot : null,
  );
}
