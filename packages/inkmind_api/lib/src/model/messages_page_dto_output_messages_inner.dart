//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/message_dto_output_audio.dart';
import 'package:inkmind_api/src/model/message_dto_output_quoted.dart';
import 'package:json_annotation/json_annotation.dart';

part 'messages_page_dto_output_messages_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MessagesPageDtoOutputMessagesInner {
  /// Returns a new [MessagesPageDtoOutputMessagesInner] instance.
  MessagesPageDtoOutputMessagesInner({

    required  this.id,

    required  this.direction,

    required  this.senderType,

    required  this.senderStaffId,

    required  this.senderStaffName,

    required  this.type,

    required  this.body,

    required  this.mediaUrl,

    required  this.mediaDownloadUrl,

    required  this.mediaMime,

    required  this.mediaName,

    required  this.mediaBytes,

    required  this.mediaWidth,

    required  this.mediaHeight,

    required  this.audio,

    required  this.status,

    required  this.timestamp,

    required  this.replyToWamid,

    required  this.quoted,

    required  this.customerReaction,

    required  this.studioReaction,

    required  this.errorDetail,

    required  this.seen,

    required  this.mediaCategory,

    required  this.whatsappMessageId,

    required  this.appointmentId,

    required  this.clientId,

    required  this.answersParkedQuestion,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'direction',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MessagesPageDtoOutputMessagesInnerDirectionEnum.unknownDefaultOpenApi,
  )


  final MessagesPageDtoOutputMessagesInnerDirectionEnum direction;



  @JsonKey(
    
    name: r'senderType',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MessagesPageDtoOutputMessagesInnerSenderTypeEnum.unknownDefaultOpenApi,
  )


  final MessagesPageDtoOutputMessagesInnerSenderTypeEnum senderType;



  @JsonKey(
    
    name: r'senderStaffId',
    required: true,
    includeIfNull: true,
  )


  final String? senderStaffId;



  @JsonKey(
    
    name: r'senderStaffName',
    required: true,
    includeIfNull: true,
  )


  final String? senderStaffName;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MessagesPageDtoOutputMessagesInnerTypeEnum.unknownDefaultOpenApi,
  )


  final MessagesPageDtoOutputMessagesInnerTypeEnum type;



  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



  @JsonKey(
    
    name: r'mediaUrl',
    required: true,
    includeIfNull: true,
  )


  final String? mediaUrl;



  @JsonKey(
    
    name: r'mediaDownloadUrl',
    required: true,
    includeIfNull: true,
  )


  final String? mediaDownloadUrl;



  @JsonKey(
    
    name: r'mediaMime',
    required: true,
    includeIfNull: true,
  )


  final String? mediaMime;



  @JsonKey(
    
    name: r'mediaName',
    required: true,
    includeIfNull: true,
  )


  final String? mediaName;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'mediaBytes',
    required: true,
    includeIfNull: true,
  )


  final int? mediaBytes;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'mediaWidth',
    required: true,
    includeIfNull: true,
  )


  final int? mediaWidth;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'mediaHeight',
    required: true,
    includeIfNull: true,
  )


  final int? mediaHeight;



  @JsonKey(
    
    name: r'audio',
    required: true,
    includeIfNull: true,
  )


  final MessageDtoOutputAudio? audio;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: true,
  unknownEnumValue: MessagesPageDtoOutputMessagesInnerStatusEnum.unknownDefaultOpenApi,
  )


  final MessagesPageDtoOutputMessagesInnerStatusEnum? status;



  @JsonKey(
    
    name: r'timestamp',
    required: true,
    includeIfNull: false,
  )


  final DateTime timestamp;



  @JsonKey(
    
    name: r'replyToWamid',
    required: true,
    includeIfNull: true,
  )


  final String? replyToWamid;



  @JsonKey(
    
    name: r'quoted',
    required: true,
    includeIfNull: true,
  )


  final MessageDtoOutputQuoted? quoted;



  @JsonKey(
    
    name: r'customerReaction',
    required: true,
    includeIfNull: true,
  )


  final String? customerReaction;



  @JsonKey(
    
    name: r'studioReaction',
    required: true,
    includeIfNull: true,
  )


  final String? studioReaction;


  @JsonKey(
    
    name: r'errorDetail',
    required: true,
    includeIfNull: true,
  )


  final String? errorDetail;



  @JsonKey(
    
    name: r'seen',
    required: true,
    includeIfNull: false,
  )


  final bool seen;



  @JsonKey(
    
    name: r'mediaCategory',
    required: true,
    includeIfNull: true,
  unknownEnumValue: MessagesPageDtoOutputMessagesInnerMediaCategoryEnum.unknownDefaultOpenApi,
  )


  final MessagesPageDtoOutputMessagesInnerMediaCategoryEnum? mediaCategory;



  @JsonKey(
    
    name: r'whatsappMessageId',
    required: true,
    includeIfNull: false,
  )


  final String whatsappMessageId;



  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: true,
  )


  final String? appointmentId;



  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: true,
  )


  final String? clientId;



  @JsonKey(
    
    name: r'answersParkedQuestion',
    required: true,
    includeIfNull: true,
  )


  final String? answersParkedQuestion;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MessagesPageDtoOutputMessagesInner &&
      other.id == id &&
      other.direction == direction &&
      other.senderType == senderType &&
      other.senderStaffId == senderStaffId &&
      other.senderStaffName == senderStaffName &&
      other.type == type &&
      other.body == body &&
      other.mediaUrl == mediaUrl &&
      other.mediaDownloadUrl == mediaDownloadUrl &&
      other.mediaMime == mediaMime &&
      other.mediaName == mediaName &&
      other.mediaBytes == mediaBytes &&
      other.mediaWidth == mediaWidth &&
      other.mediaHeight == mediaHeight &&
      other.audio == audio &&
      other.status == status &&
      other.timestamp == timestamp &&
      other.replyToWamid == replyToWamid &&
      other.quoted == quoted &&
      other.customerReaction == customerReaction &&
      other.studioReaction == studioReaction &&
      other.errorDetail == errorDetail &&
      other.seen == seen &&
      other.mediaCategory == mediaCategory &&
      other.whatsappMessageId == whatsappMessageId &&
      other.appointmentId == appointmentId &&
      other.clientId == clientId &&
      other.answersParkedQuestion == answersParkedQuestion;

    @override
    int get hashCode =>
        id.hashCode +
        direction.hashCode +
        senderType.hashCode +
        (senderStaffId == null ? 0 : senderStaffId.hashCode) +
        (senderStaffName == null ? 0 : senderStaffName.hashCode) +
        type.hashCode +
        body.hashCode +
        (mediaUrl == null ? 0 : mediaUrl.hashCode) +
        (mediaDownloadUrl == null ? 0 : mediaDownloadUrl.hashCode) +
        (mediaMime == null ? 0 : mediaMime.hashCode) +
        (mediaName == null ? 0 : mediaName.hashCode) +
        (mediaBytes == null ? 0 : mediaBytes.hashCode) +
        (mediaWidth == null ? 0 : mediaWidth.hashCode) +
        (mediaHeight == null ? 0 : mediaHeight.hashCode) +
        (audio == null ? 0 : audio.hashCode) +
        (status == null ? 0 : status.hashCode) +
        timestamp.hashCode +
        (replyToWamid == null ? 0 : replyToWamid.hashCode) +
        (quoted == null ? 0 : quoted.hashCode) +
        (customerReaction == null ? 0 : customerReaction.hashCode) +
        (studioReaction == null ? 0 : studioReaction.hashCode) +
        (errorDetail == null ? 0 : errorDetail.hashCode) +
        seen.hashCode +
        (mediaCategory == null ? 0 : mediaCategory.hashCode) +
        whatsappMessageId.hashCode +
        (appointmentId == null ? 0 : appointmentId.hashCode) +
        (clientId == null ? 0 : clientId.hashCode) +
        (answersParkedQuestion == null ? 0 : answersParkedQuestion.hashCode);

  factory MessagesPageDtoOutputMessagesInner.fromJson(Map<String, dynamic> json) => _$MessagesPageDtoOutputMessagesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$MessagesPageDtoOutputMessagesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum MessagesPageDtoOutputMessagesInnerDirectionEnum {
@JsonValue(r'inbound')
inbound(r'inbound'),
@JsonValue(r'outbound')
outbound(r'outbound'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MessagesPageDtoOutputMessagesInnerDirectionEnum(this.value);

final String value;

@override
String toString() => value;
}



enum MessagesPageDtoOutputMessagesInnerSenderTypeEnum {
@JsonValue(r'customer')
customer(r'customer'),
@JsonValue(r'ai_bot')
aiBot(r'ai_bot'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MessagesPageDtoOutputMessagesInnerSenderTypeEnum(this.value);

final String value;

@override
String toString() => value;
}



enum MessagesPageDtoOutputMessagesInnerTypeEnum {
@JsonValue(r'text')
text(r'text'),
@JsonValue(r'image')
image(r'image'),
@JsonValue(r'audio')
audio(r'audio'),
@JsonValue(r'document')
document(r'document'),
@JsonValue(r'template')
template(r'template'),
@JsonValue(r'interactive')
interactive(r'interactive'),
@JsonValue(r'video')
video(r'video'),
@JsonValue(r'location')
location(r'location'),
@JsonValue(r'sticker')
sticker(r'sticker'),
@JsonValue(r'contacts')
contacts(r'contacts'),
@JsonValue(r'reaction')
reaction(r'reaction'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MessagesPageDtoOutputMessagesInnerTypeEnum(this.value);

final String value;

@override
String toString() => value;
}



enum MessagesPageDtoOutputMessagesInnerStatusEnum {
@JsonValue(r'sent')
sent(r'sent'),
@JsonValue(r'delivered')
delivered(r'delivered'),
@JsonValue(r'read')
read(r'read'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MessagesPageDtoOutputMessagesInnerStatusEnum(this.value);

final String value;

@override
String toString() => value;
}



enum MessagesPageDtoOutputMessagesInnerMediaCategoryEnum {
@JsonValue(r'inspiration')
inspiration(r'inspiration'),
@JsonValue(r'verification')
verification(r'verification'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MessagesPageDtoOutputMessagesInnerMediaCategoryEnum(this.value);

final String value;

@override
String toString() => value;
}


