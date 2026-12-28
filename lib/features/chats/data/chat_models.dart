import 'dart:typed_data';

import '../../../ui/ui.dart';
import '../../settings/data/customer_bot_models.dart' show BotLevel;

export '../../../ui/app_message_mark.dart' show DeliveryStatus;

/// Who is handling a conversation. Matches the server's `status`.
enum ChatStatus { botActive, escalated, staffHandling, closed }

/// Who answers the customer now. Matches the server's `control`.
enum ChatControl { bot, staff, paused, blocked }

enum BotTurnPhase { cooldown, typing }

/// One row of the inbox.
class ChatSummary {
  const ChatSummary({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.status,
    this.control = ChatControl.bot,
    required this.lastMessagePreview,
    required this.unreadCount,
    this.staffCallReason,
    this.staffCallDetails,
    this.lastMessageAt,
    this.lastMessageSender,
    this.windowExpiresAt,
    this.botTurnPhase,
    this.botLevelOverride,
    this.language = ChatLanguage.he,
    this.pausedUntil,
    this.draftWaiting = false,
    this.openParkedQuestions = 0,
    this.customerBlacklisted = false,
    this.archivedAt,
    this.markedUnread = false,
    this.pinnedBy = const [],
    this.mutedBy = const [],
    this.pastChatId,
  });

  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;

  /// The customer is on the studio's blacklist: the row and the conversation's header carry the warning.
  final bool customerBlacklisted;
  final ChatStatus status;
  final ChatControl control;

  /// While [control] is paused: when the bot answers again.
  final DateTime? pausedUntil;

  /// A reply the bot wrote waits for staff to send, edit or drop.
  final bool draftWaiting;

  /// Questions the bot could not answer and parked for staff, still unanswered; the bot keeps booking meanwhile.
  final int openParkedQuestions;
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

  /// The language the bot writes to this customer in: set by the customer's messages, or by staff.
  final ChatLanguage language;

  /// Put away in the archive, for the whole studio; the customer's next message brings it back.
  final DateTime? archivedAt;

  /// Staff marked it as unread by hand, for the whole studio, whatever [unreadCount] says.
  final bool markedUnread;

  /// The staff members who pinned it to the top of their list, and those who get no notification of its new messages.
  final List<String> pinnedBy;
  final List<String> mutedBy;

  /// The WhatsApp chat they had before the studio worked here, brought in from the phone: it shows above the messages.
  final String? pastChatId;

  bool get archived => archivedAt != null;
  bool get unread => unreadCount > 0 || markedUnread;

  /// Not in the working list: put away, or closed for good.
  bool get putAway => archived || status == ChatStatus.closed;

  bool pinnedFor(String? staffId) => pinnedBy.contains(staffId);
  bool mutedFor(String? staffId) => mutedBy.contains(staffId);

  /// WhatsApp only lets the studio write freely for 24 hours after the customer's last message.
  bool windowOpen(DateTime now) =>
      windowExpiresAt != null && windowExpiresAt!.isAfter(now);

  /// The bot is on duty and the staff has not taken over.
  bool get botActive =>
      control == ChatControl.bot && status != ChatStatus.closed;

  bool get paused => control == ChatControl.paused;
  bool get blocked => control == ChatControl.blocked;

  /// Needs a person: the bot called the staff, or the staff already took over.
  bool get needsStaff =>
      status == ChatStatus.escalated && control == ChatControl.staff;

  ChatSummary copyWith({
    ChatStatus? status,
    int? unreadCount,
    String? lastMessagePreview,
    DateTime? lastMessageAt,
    MessageSender? lastMessageSender,
    DateTime? Function()? archivedAt,
    bool? markedUnread,
    List<String>? pinnedBy,
    List<String>? mutedBy,
  }) => ChatSummary(
    id: id,
    customerId: customerId,
    customerName: customerName,
    customerPhone: customerPhone,
    customerBlacklisted: customerBlacklisted,
    status: status ?? this.status,
    control: control,
    pausedUntil: pausedUntil,
    draftWaiting: draftWaiting,
    openParkedQuestions: openParkedQuestions,
    staffCallReason: staffCallReason,
    staffCallDetails: staffCallDetails,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
    lastMessageSender: lastMessageSender ?? this.lastMessageSender,
    windowExpiresAt: windowExpiresAt,
    unreadCount: unreadCount ?? this.unreadCount,
    botTurnPhase: botTurnPhase,
    botLevelOverride: botLevelOverride,
    language: language,
    archivedAt: archivedAt == null ? this.archivedAt : archivedAt(),
    markedUnread: markedUnread ?? this.markedUnread,
    pinnedBy: pinnedBy ?? this.pinnedBy,
    mutedBy: mutedBy ?? this.mutedBy,
    pastChatId: pastChatId,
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

enum MediaCategory { inspiration, verification }

/// What the app knows about a message's file before it downloads it.
class MessageMedia {
  const MessageMedia({
    required this.url,
    this.downloadUrl,
    this.mime,
    this.name,
    this.bytes,
    this.width,
    this.height,
  });

  /// A time-limited link to the file.
  final String url;

  /// The same file, saved under its name instead of shown.
  final String? downloadUrl;
  final String? mime;
  final String? name;
  final int? bytes;

  /// A picture's width and height as shown; null for other files.
  final int? width;
  final int? height;
}

/// A file picked on this device for the next send.
class PickedAttachment {
  const PickedAttachment({
    required this.bytes,
    required this.name,
    required this.mime,
    this.width,
    this.height,
    this._size,
  });

  /// Empty for a file too big to send ([size] tells): a long video would not fit in memory.
  final Uint8List bytes;
  final int? _size;
  int get size => _size ?? bytes.length;
  final String name;
  final String mime;
  final int? width;
  final int? height;

  bool get isPicture => mime.startsWith('image/');
}

/// The message another one answers, as much of it as a quote shows.
class QuotedMessage {
  const QuotedMessage({required this.id, required this.sender, required this.body, this.senderName, this.type = 'text', this.wamid});

  factory QuotedMessage.of(ChatMessage m) => QuotedMessage(id: m.id, sender: m.sender, body: m.body, senderName: m.senderName, type: m.type, wamid: m.wamid);

  final String id;
  final MessageSender sender;
  final String? senderName;
  final String type;
  final String body;

  /// What a send names to answer it. Only on a quote made on this device: the server's copy of a message names it itself.
  final String? wamid;
}

/// One message in a thread.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.body,
    required this.timestamp,
    this.type = 'text',
    this.mediaUrl,
    this.media,
    this.status,
    this.errorDetail,
    this.mediaCategory,
    this.senderName,
    this.clientId,
    this.attachment,
    this.progress,
    this.audio,
    this.localVoice,
    this.answersParkedQuestion,
    this.wamid,
    this.quoted,
    this.customerReaction,
    this.studioReaction,
  });

  final String id;
  final MessageSender sender;

  /// The id this device gave its own send; the server keeps it, so the server's copy replaces exactly that send and a
  /// retry of it is never sent twice.
  final String? clientId;

  /// The staff member who sent it; null for the customer, the bot, and staff the server does not name.
  final String? senderName;
  final String body;
  final DateTime timestamp;
  final String type;
  final String? mediaUrl;
  final MessageMedia? media;
  final DeliveryStatus? status;
  final String? errorDetail;
  final MediaCategory? mediaCategory;

  /// A staff message sent as the answer to a parked question: that question's id.
  final String? answersParkedQuestion;

  /// WhatsApp's own id of the message: what an answer to it names. Null until WhatsApp has it.
  final String? wamid;

  /// The message this one answers.
  final QuotedMessage? quoted;

  /// The emoji the customer, and the studio, put on this message.
  final String? customerReaction;
  final String? studioReaction;

  /// A message WhatsApp knows can be answered with a quote and get an emoji.
  bool get reachable => wamid != null && !local && !failed;

  /// The file this device is sending: drawn from its bytes until the server's copy arrives, and sent again on retry.
  final PickedAttachment? attachment;

  /// 0 to 1 while [attachment] uploads.
  final double? progress;

  bool get failed => status == DeliveryStatus.failed;
  bool get sending => status == DeliveryStatus.sending;

  /// Made on this device (a send waiting for the server, or one that failed), not loaded from it.
  bool get local => id.startsWith(localIdPrefix);
  static const localIdPrefix = 'local-';

  /// The same for a message sent from this device and for the server's copy that takes its place, so its bubble stays
  /// the same bubble.
  String get key => clientId == null ? id : '$localIdPrefix$clientId';

  bool get isImage => type == 'image';

  /// A file drawn as a file card: a document or a video (the app has no video player).
  bool get isFile => type == 'document' || type == 'video';

  ChatMessage copyWith({
    DeliveryStatus? status,
    String? errorDetail,
    double? progress,
    bool clearProgress = false,
    PickedAttachment? attachment,
    String? Function()? studioReaction,
  }) =>
      ChatMessage(
        id: id,
        sender: sender,
        body: body,
        timestamp: timestamp,
        type: type,
        mediaUrl: mediaUrl,
        media: media,
        status: status ?? this.status,
        errorDetail: errorDetail ?? this.errorDetail,
        mediaCategory: mediaCategory,
        senderName: senderName,
        clientId: clientId,
        audio: audio,
        localVoice: localVoice,
        answersParkedQuestion: answersParkedQuestion,
        wamid: wamid,
        quoted: quoted,
        customerReaction: customerReaction,
        studioReaction: studioReaction == null ? this.studioReaction : studioReaction(),
        attachment: attachment ?? this.attachment,
        progress: clearProgress ? null : (progress ?? this.progress),
      );
  bool get isVoice => type == 'audio';

  /// A voice note's length and waveform; null for other messages, and until the server has made the player's copy.
  final VoiceInfo? audio;

  /// The recording of a voice note sent from this device, kept until the server has it so "try again" can resend it.
  final VoiceClip? localVoice;
}

/// What the player needs to draw a voice note before it plays.
class VoiceInfo {
  const VoiceInfo({required this.duration, required this.waveform});
  final Duration duration;

  /// Bar heights 0..100, oldest sound first.
  final List<int> waveform;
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
    this.description = '',
    this.languageCode = 'he',
  });
  final String name;
  final String displayName;

  /// When the template is sent, from the server's one catalog.
  final String description;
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

/// The languages the bot writes in; any other language goes to staff.
enum ChatLanguage {
  he('he', 'עברית'),
  en('en', 'English');

  const ChatLanguage(this.wire, this.label);
  final String wire;
  final String label;
}
