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
  const ThreadPanel({required this.title, this.description = '', this.primary, this.secondary});
  final String title;
  final String description;
  final PanelButton? primary;
  final PanelButton? secondary;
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
  const ThreadProblems({this.uploadError, this.templateRejected = false, this.whatsappDown = false});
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

/// Why the bot handed the conversation to the staff, in words.
String staffReasonLabel(String? reason) => switch (reason) {
  'consultation_alert' => 'נדרש ייעוץ',
  'slot_conflict' => 'התנגשות תורים',
  'cancel_request' => 'בקשת ביטול',
  'reschedule_request' => 'בקשת שינוי מועד',
  'artist_assignment' => 'שיבוץ אמן',
  'touch_up_request' => 'בקשת תיקון',
  'complaint' => 'תלונה',
  'security_alert' => 'התראת אבטחה',
  'no_show' => 'לא הגיע לתור',
  'ai_error' => 'תקלת מודל AI',
  'whatsapp_error' => 'תקלת וואטסאפ',
  _ => 'נדרשת התערבות',
};

String _money(int v) => '₪$v';

String _range(AppointmentBrief? a) {
  if (a?.priceMin == null || a?.priceMax == null) return '';
  return '${_money(a!.priceMin!)}–${_money(a.priceMax!)}';
}

String _apptLine(AppointmentBrief? a, {bool price = false}) {
  if (a == null) return '';
  final parts = [a.when, if (a.staffName != null) a.staffName!, if (price && _range(a).isNotEmpty) _range(a)];
  return parts.join(' · ');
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
  final lastStaff = messages.where((m) => m.sender == MessageSender.staff).lastOrNull;
  final lastFailed = lastStaff?.failed == true && messages.isNotEmpty && messages.last == lastStaff;

  ThreadPanel? panel;
  String? banner;
  var bannerTone = FeedbackTone.danger;

  // 1. The bot called for a person: the reason decides the card.
  if (chat.needsStaff) {
    tone = StatusTone.danger;
    final reason = chat.staffCallReason;
    label = staffReasonLabel(reason);
    panel = switch (reason) {
      'slot_conflict' => const ThreadPanel(
        title: 'התנגשות תורים',
        description: 'יש כבר תור באותו מועד. בחרו מועד חלופי.',
        primary: PanelButton('בחירת מועד חלופי', PanelAction.chooseOtherSlot),
      ),
      'cancel_request' => ThreadPanel(
        title: 'הלקוח ביקש לבטל',
        description: _apptLine(appointment),
        primary: const PanelButton('אישור ביטול', PanelAction.confirmCancellation),
        secondary: const PanelButton('שיחה עם הלקוח', PanelAction.talkToCustomer),
      ),
      'security_alert' => const ThreadPanel(
        title: 'התראת אבטחה',
        description: 'זוהתה בקשה חשודה בשיחה. הבוט הושהה עד לבדיקה.',
        primary: PanelButton('בדיקת השיחה', PanelAction.reviewChat),
        secondary: PanelButton('חסימת לקוח', PanelAction.talkToCustomer),
      ),
      'ai_error' => const ThreadPanel(
        title: 'תקלת מודל AI',
        description: 'הבוט לא הצליח לענות והפסיק לטפל בשיחה. אפשר לענות ידנית.',
        primary: PanelButton('קחו את השיחה', PanelAction.takeOver),
        secondary: PanelButton('ניסיון חוזר לבוט', PanelAction.retryBot),
      ),
      'whatsapp_error' => const ThreadPanel(
        title: 'תקלת וואטסאפ',
        description: 'הודעות לא נשלחות כרגע. בדקו את החיבור לוואטסאפ בהגדרות.',
        primary: PanelButton('בדיקת חיבור', PanelAction.checkConnection),
        secondary: PanelButton('פתיחת הגדרות', PanelAction.openSettings),
      ),
      _ => ThreadPanel(
        title: label,
        description: chat.staffCallReason == 'consultation_alert' ? 'הלקוח שאל שאלה שהבוט לא יכול לענות עליה' : 'הבוט מבקש שמישהו מהצוות ייקח את השיחה.',
        primary: chat.staffCallReason == 'consultation_alert' ? const PanelButton('הצעת מחיר', PanelAction.sendPriceQuote) : null,
      ),
    };
  } else if (chat.status == ChatStatus.staffHandling) {
    label = chat.state == ChatState.awaitPriceOffer || chat.state == ChatState.awaitPayment ? label : 'צוות מטפל';
    if (label == 'צוות מטפל') tone = StatusTone.info;
  }

  // 2. A state that needs the staff's input even when nobody called.
  panel ??= switch (chat.state) {
    ChatState.awaitPriceOffer => ThreadPanel(
      title: 'הלקוח מחכה להצעת מחיר',
      description: appointment == null ? '' : '${_apptLine(appointment)}${appointment.description == null ? '' : ' · ${appointment.description}'}',
      primary: PanelButton(appointment?.isSketch == true ? 'אישור פגישת סקיצה' : 'שליחת הצעת מחיר', appointment?.isSketch == true ? PanelAction.sendSketchApproval : PanelAction.sendPriceQuote),
    ),
    ChatState.awaitPayment when appointment?.hasReceipt == true && appointment?.depositPaid != true => ThreadPanel(
      title: 'קבלה התקבלה, מקדמה ${_money(appointment!.deposit ?? 0)}',
      description: _apptLine(appointment, price: true),
      primary: const PanelButton('אישור מקדמה', PanelAction.reviewReceipt),
      secondary: const PanelButton('בקשת קבלה ברורה', PanelAction.requestClearReceipt),
    ),
    ChatState.awaitPayment => ThreadPanel(
      title: 'ממתינים לקבלה מהלקוח',
      description: '${appointment?.deposit == null ? '' : 'מקדמה ${_money(appointment!.deposit!)} · '}${_apptLine(appointment)}'.trim(),
      secondary: const PanelButton('אישור מקדמה ללא קבלה', PanelAction.confirmDeposit),
    ),
    ChatState.awaitHealthNotice => const ThreadPanel(title: 'ממתינים להצהרת בריאות מהלקוח', description: 'הבוט ממשיך לעקוב. אפשר לכתוב ללקוח בכל רגע.'),
    ChatState.awaitFinalConfirmation => ThreadPanel(title: 'ממתינים לאישור סופי מהלקוח', description: _apptLine(appointment)),
    _ => null,
  };

  // 3. Failures worth a banner.
  if (problems.uploadError != null) {
    banner = problems.uploadError;
  } else if (lastFailed) {
    banner = 'ההודעה האחרונה לא נשלחה. נסו שוב.';
  }
  if (!windowOpen && chat.status != ChatStatus.closed) {
    banner ??= problems.templateRejected ? 'החלון נסגר, והתבנית נדחתה על ידי וואטסאפ.' : 'חלון 24 השעות נסגר. אפשר לשלוח רק תבנית.';
    bannerTone = FeedbackTone.warning;
    if (problems.templateRejected) {
      bannerTone = FeedbackTone.danger;
      panel = const ThreadPanel(
        title: 'שליחת התבנית נכשלה',
        description: 'וואטסאפ דחתה את התבנית. בחרו תבנית אחרת או המתינו לתשובת הלקוח.',
        primary: PanelButton('בחירת תבנית אחרת', PanelAction.chooseOtherTemplate),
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
    typing: chat.botTurnPhase == BotTurnPhase.typing
        ? MessageSender.bot
        : null,
  );
}
