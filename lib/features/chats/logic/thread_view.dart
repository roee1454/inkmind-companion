import '../data/chat_models.dart';
import '../../../ui/ui.dart';

/// What a button of the thread's action panel does. The screen maps each to its modal or call.
enum PanelAction {
  openBotCards,
  endPause,
  block,
  unblock,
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

  /// A blocked customer: staff may write, but the conversation does not go back to the bot.
  composerOnly,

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

String _two(int n) => n.toString().padLeft(2, '0');

/// "עד 20.12 14:00", in local time.
String pausedUntilLabel(DateTime until) {
  final l = until.toLocal();
  return 'עד ${l.day}.${l.month} ${_two(l.hour)}:${_two(l.minute)}';
}

/// Who answers now, as the header says it.
(String, StatusTone) _controlLabel(ChatSummary chat) => switch (chat.control) {
  ChatControl.blocked => ('לקוח חסום', StatusTone.neutral),
  ChatControl.paused => (
    chat.pausedUntil == null
        ? 'הבוט מושהה'
        : 'הבוט מושהה ${pausedUntilLabel(chat.pausedUntil!)}',
    StatusTone.neutral,
  ),
  ChatControl.staff => ('צוות מטפל', StatusTone.info),
  ChatControl.bot when chat.draftWaiting => (
    'טיוטה לאישור',
    StatusTone.warning,
  ),
  ChatControl.bot => ('הבוט עונה', StatusTone.info),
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
  'customer_asked_for_human' => 'ביקש לדבר עם אדם',
  'foreign_language' => 'שפה זרה',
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
  'customer_asked_for_human' =>
    'הלקוח ביקש לדבר עם אדם ולא עם הבוט. הבוט מחכה עד שתחזירו אליו את השיחה.',
  'foreign_language' => 'הלקוח כתב בשפה שהבוט לא עונה בה. הבוט שלח שורה קצרה באנגלית שמישהו יחזור אליו.',
  'unhandled_query' => 'הלקוח שאל משהו שאין לבוט עליו תשובה מהסטודיו, או שהבוט לא הצליח לטפל בבקשה.',
  'security_alert' => 'הבוט זיהה ניסיון חשוד בשיחה, למשל הוראות שנועדו לשנות את התנהגותו. הבוט הושהה עד שתבדקו.',
  'no_show' => 'הלקוח לא הגיע לתור שנקבע.',
  'system_model_error' || 'ai_error' => 'קריאה למודל ה-AI נכשלה, והבוט לא ענה ללקוח. הלקוח קיבל הודעה שמישהו יחזור אליו.',
  'system_whatsapp_error' ||
  'whatsapp_error' => 'שליחת הודעה בוואטסאפ נכשלה. בדקו את החיבור בהגדרות.',
  'system_database_error' => 'הייתה תקלה פנימית בטיפול בהודעה, והבוט לא ענה. הלקוח קיבל הודעה שמישהו יחזור אליו.',
  _ => 'הבוט ביקש שמישהו מהצוות ייקח את השיחה.',
};

/// The card for a paused or blocked conversation; null otherwise.
ThreadPanel? controlPanel(ChatSummary chat) => switch (chat.control) {
  ChatControl.blocked => const ThreadPanel(
    title: 'הלקוח חסום',
    description:
        'ההודעות שלו נשמרות, הבוט לא עונה ואין התראות. אפשר עדיין לכתוב לו.',
    primary: PanelButton('ביטול החסימה', PanelAction.unblock),
  ),
  ChatControl.paused => ThreadPanel(
    title: chat.pausedUntil == null
        ? 'הבוט מושהה'
        : 'הבוט מושהה ${pausedUntilLabel(chat.pausedUntil!)}',
    description: 'עד אז הבוט והתזכורות שותקים. בסוף ההשהיה הבוט עונה על מה שהלקוח כתב בינתיים.',
    primary: const PanelButton('החזרה לבוט עכשיו', PanelAction.endPause),
  ),
  _ => null,
};

/// The card for a conversation the bot handed over. The reason decides the text and the buttons; decisions about
/// a request, a proof or a cancellation are on the decision cards. Every card says why, in a sheet.
ThreadPanel staffReasonPanel({
  required ChatSummary chat,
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
  const cards = PanelButton('כרטיסי החלטה', PanelAction.openBotCards);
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
    'price_offering' => card(
      title: 'הלקוח מחכה להערכת מחיר',
      description: 'ההערכה נשלחת מכרטיס ההחלטה של האמן.',
      primary: cards,
      secondary: answer,
    ),
    'receipt_verification' => card(
      description: 'אימות או דחייה של האסמכתא נעשים בכרטיס ההחלטה.',
      primary: cards,
      secondary: answer,
    ),
    'slot_conflict' => card(
      description: 'יש כבר תור באותו מועד. אפשר להציע מועד אחר בכרטיס ההחלטה או לכתוב ללקוח.',
      primary: cards,
      secondary: answer,
    ),
    'cancel_request' => card(
      title: 'הלקוח ביקש לבטל',
      description: 'ההחלטה על ביטול קרוב לתור נמצאת בכרטיסי ההחלטה.',
      primary: cards,
      secondary: answer,
    ),
    'reschedule_request' => card(
      title: 'הלקוח ביקש לשנות מועד',
      description: 'הלקוח ביקש להזיז תור קיים.',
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
      secondary: const PanelButton('חסימת לקוח', PanelAction.block),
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

/// Works out what the thread shows from the conversation and what went wrong.
ThreadView deriveThreadView({
  required ChatSummary chat,
  required List<ChatMessage> messages,
  required DateTime now,
  ThreadProblems problems = ThreadProblems.none,
}) {
  var (label, tone) = _controlLabel(chat);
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
      lastCustomerMessage: messages
          .where(
            (m) => m.sender == MessageSender.client && m.body.trim().isNotEmpty,
          )
          .lastOrNull
          ?.body,
    );
  }

  // 2. A pause or a block says so, with the way back.
  panel ??= controlPanel(chat);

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
  } else if (chat.blocked) {
    footer = ThreadFooter.composerOnly;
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
