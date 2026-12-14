import '../../../ui/ui.dart';
import '../../settings/data/customer_bot_models.dart' show BotLevel;

/// Who is handling a conversation. Matches the server's `status`.
enum ChatStatus { botActive, escalated, staffHandling, closed }

/// Where the booking flow is. Matches the server's `state`.
enum ChatState {
  newLead,
  wantsToBook,
  collectingInfo,
  waitlist,
  awaitPriceOffer,
  awaitHealthNotice,
  awaitPayment,
  awaitFinalConfirmation,
  awaitingAppointment,
  projectInProgress,
  awaitNpsScore,
  completed,
}

enum BotTurnPhase { cooldown, typing }

/// One row of the inbox.
class ChatSummary {
  const ChatSummary({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.status,
    required this.state,
    required this.lastMessagePreview,
    required this.unreadCount,
    this.staffCallReason,
    this.staffCallDetails,
    this.lastMessageAt,
    this.lastMessageSender,
    this.windowExpiresAt,
    this.botTurnPhase,
    this.botLevelOverride,
  });

  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final ChatStatus status;
  final ChatState state;
  final String? staffCallReason;

  /// Why the bot called the staff, in the bot's words; null when it gave no explanation.
  final String? staffCallDetails;
  final DateTime? lastMessageAt;
  final String lastMessagePreview;
  final MessageSender? lastMessageSender;
  final DateTime? windowExpiresAt;
  final int unreadCount;
  final BotTurnPhase? botTurnPhase;

  /// The level staff set for the bot in this conversation; null follows the studio.
  final BotLevel? botLevelOverride;

  /// WhatsApp only lets the studio write freely for 24 hours after the customer's last message.
  bool windowOpen(DateTime now) =>
      windowExpiresAt != null && windowExpiresAt!.isAfter(now);

  /// The bot is on duty and the staff has not taken over.
  bool get botActive => status == ChatStatus.botActive;

  /// Needs a person: the bot called the staff, or the staff already took over.
  bool get needsStaff => status == ChatStatus.escalated;

  ChatSummary copyWith({
    ChatStatus? status,
    int? unreadCount,
    String? lastMessagePreview,
    DateTime? lastMessageAt,
    MessageSender? lastMessageSender,
  }) => ChatSummary(
    id: id,
    customerId: customerId,
    customerName: customerName,
    customerPhone: customerPhone,
    status: status ?? this.status,
    state: state,
    staffCallReason: staffCallReason,
    staffCallDetails: staffCallDetails,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
    lastMessageSender: lastMessageSender ?? this.lastMessageSender,
    windowExpiresAt: windowExpiresAt,
    unreadCount: unreadCount ?? this.unreadCount,
    botTurnPhase: botTurnPhase,
    botLevelOverride: botLevelOverride,
  );
}

/// A reply the new bot engine wrote at the supervised level and kept for staff: send it, edit it first, or drop it.
class BotDraft {
  const BotDraft({
    required this.turnId,
    required this.text,
    required this.createdAt,
  });

  final String turnId;
  final String text;
  final DateTime createdAt;
}

enum DeliveryStatus { sent, delivered, read, failed }

enum MediaCategory { inspiration, verification }

/// One message in a thread.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.body,
    required this.timestamp,
    this.type = 'text',
    this.mediaUrl,
    this.status,
    this.errorDetail,
    this.mediaCategory,
    this.senderName,
  });

  final String id;
  final MessageSender sender;

  /// The staff member who sent it; null for the customer, the bot, and staff the server does not name.
  final String? senderName;
  final String body;
  final DateTime timestamp;
  final String type;
  final String? mediaUrl;
  final DeliveryStatus? status;
  final String? errorDetail;
  final MediaCategory? mediaCategory;

  bool get failed => status == DeliveryStatus.failed;
  bool get isImage => type == 'image';
}

/// One page of a thread, oldest first.
class MessagesPage {
  const MessagesPage({required this.messages, required this.hasMore});
  final List<ChatMessage> messages;
  final bool hasMore;
}

/// A message template WhatsApp approved for sending outside the 24-hour window.
class MessageTemplate {
  const MessageTemplate({
    required this.name,
    required this.displayName,
    required this.bodyText,
    required this.params,
    this.languageCode = 'he',
  });
  final String name;
  final String displayName;
  final String bodyText;
  final List<String> params;
  final String languageCode;

  String render(List<String> values) {
    var text = bodyText;
    for (var i = 0; i < params.length; i++) {
      text = text.replaceAll(
        '{{${i + 1}}}',
        i < values.length && values[i].isNotEmpty ? values[i] : '{{${i + 1}}}',
      );
    }
    return text;
  }
}

/// What the customer filled in the health declaration.
class HealthDeclaration {
  const HealthDeclaration({
    required this.signed,
    this.signedAt,
    this.allergies,
    this.medicalNotes,
    this.answers = const {},
  });
  final bool signed;
  final DateTime? signedAt;
  final String? allergies;
  final String? medicalNotes;

  /// Question to answer, in the order the form asked them.
  final Map<String, String> answers;
}

/// The appointment a conversation is about, as far as the thread's action panel and its modals need it.
class AppointmentBrief {
  const AppointmentBrief({
    required this.id,
    required this.type,
    required this.when,
    required this.staffName,
    this.description,
    this.priceMin,
    this.priceMax,
    this.deposit,
    this.depositPaid = false,
    this.receiptUrl,
    this.slotConfirmed = false,
    required this.health,
  });
  final String id;

  /// `tattoo` or `sketch`.
  final String type;
  final String when;
  final String? staffName;
  final String? description;
  final int? priceMin;
  final int? priceMax;
  final int? deposit;
  final bool depositPaid;
  final String? receiptUrl;
  final bool slotConfirmed;
  final HealthDeclaration health;

  bool get isSketch => type == 'sketch';
  bool get hasReceipt => receiptUrl != null;
}

/// A customer the studio can start a conversation with.
class CustomerLite {
  const CustomerLite({
    required this.id,
    required this.name,
    required this.phone,
    this.chatId,
  });
  final String id;
  final String name;
  final String phone;

  /// Set when the customer already has a conversation.
  final String? chatId;
}
