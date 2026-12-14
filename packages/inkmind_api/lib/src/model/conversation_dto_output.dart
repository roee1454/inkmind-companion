//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'conversation_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConversationDtoOutput {
  /// Returns a new [ConversationDtoOutput] instance.
  ConversationDtoOutput({

    required  this.id,

    required  this.customerId,

    required  this.customerName,

    required  this.customerPhone,

    required  this.customerSource,

    required  this.status,

    required  this.state,

    required  this.staffCallReason,

    required  this.staffCallDetails,

    required  this.lastMessageAt,

    required  this.lastMessagePreview,

    required  this.lastMessageSender,

    required  this.windowExpiresAt,

    required  this.unreadCount,

    required  this.botTurnPhase,

    required  this.control,

    required  this.botLevelOverride,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'customerId',
    required: true,
    includeIfNull: false,
  )


  final String customerId;



  @JsonKey(
    
    name: r'customerName',
    required: true,
    includeIfNull: false,
  )


  final String customerName;



  @JsonKey(
    
    name: r'customerPhone',
    required: true,
    includeIfNull: false,
  )


  final String customerPhone;



  @JsonKey(
    
    name: r'customerSource',
    required: true,
    includeIfNull: true,
  )


  final String? customerSource;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ConversationDtoOutputStatusEnum.unknownDefaultOpenApi,
  )


  final ConversationDtoOutputStatusEnum status;



  @JsonKey(
    
    name: r'state',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ConversationDtoOutputStateEnum.unknownDefaultOpenApi,
  )


  final ConversationDtoOutputStateEnum state;



  @JsonKey(
    
    name: r'staffCallReason',
    required: true,
    includeIfNull: true,
  )


  final String? staffCallReason;



  @JsonKey(
    
    name: r'staffCallDetails',
    required: true,
    includeIfNull: true,
  )


  final String? staffCallDetails;



  @JsonKey(
    
    name: r'lastMessageAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? lastMessageAt;



  @JsonKey(
    
    name: r'lastMessagePreview',
    required: true,
    includeIfNull: false,
  )


  final String lastMessagePreview;



  @JsonKey(
    
    name: r'lastMessageSender',
    required: true,
    includeIfNull: true,
  unknownEnumValue: ConversationDtoOutputLastMessageSenderEnum.unknownDefaultOpenApi,
  )


  final ConversationDtoOutputLastMessageSenderEnum? lastMessageSender;



  @JsonKey(
    
    name: r'windowExpiresAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? windowExpiresAt;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'unreadCount',
    required: true,
    includeIfNull: false,
  )


  final int unreadCount;



  @JsonKey(
    
    name: r'botTurnPhase',
    required: true,
    includeIfNull: true,
  unknownEnumValue: ConversationDtoOutputBotTurnPhaseEnum.unknownDefaultOpenApi,
  )


  final ConversationDtoOutputBotTurnPhaseEnum? botTurnPhase;



  @JsonKey(
    
    name: r'control',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ConversationDtoOutputControlEnum.unknownDefaultOpenApi,
  )


  final ConversationDtoOutputControlEnum control;



  @JsonKey(
    
    name: r'botLevelOverride',
    required: true,
    includeIfNull: true,
  unknownEnumValue: ConversationDtoOutputBotLevelOverrideEnum.unknownDefaultOpenApi,
  )


  final ConversationDtoOutputBotLevelOverrideEnum? botLevelOverride;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConversationDtoOutput &&
      other.id == id &&
      other.customerId == customerId &&
      other.customerName == customerName &&
      other.customerPhone == customerPhone &&
      other.customerSource == customerSource &&
      other.status == status &&
      other.state == state &&
      other.staffCallReason == staffCallReason &&
      other.staffCallDetails == staffCallDetails &&
      other.lastMessageAt == lastMessageAt &&
      other.lastMessagePreview == lastMessagePreview &&
      other.lastMessageSender == lastMessageSender &&
      other.windowExpiresAt == windowExpiresAt &&
      other.unreadCount == unreadCount &&
      other.botTurnPhase == botTurnPhase &&
      other.control == control &&
      other.botLevelOverride == botLevelOverride;

    @override
    int get hashCode =>
        id.hashCode +
        customerId.hashCode +
        customerName.hashCode +
        customerPhone.hashCode +
        (customerSource == null ? 0 : customerSource.hashCode) +
        status.hashCode +
        state.hashCode +
        (staffCallReason == null ? 0 : staffCallReason.hashCode) +
        (staffCallDetails == null ? 0 : staffCallDetails.hashCode) +
        (lastMessageAt == null ? 0 : lastMessageAt.hashCode) +
        lastMessagePreview.hashCode +
        (lastMessageSender == null ? 0 : lastMessageSender.hashCode) +
        (windowExpiresAt == null ? 0 : windowExpiresAt.hashCode) +
        unreadCount.hashCode +
        (botTurnPhase == null ? 0 : botTurnPhase.hashCode) +
        control.hashCode +
        (botLevelOverride == null ? 0 : botLevelOverride.hashCode);

  factory ConversationDtoOutput.fromJson(Map<String, dynamic> json) => _$ConversationDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ConversationDtoOutputStatusEnum {
@JsonValue(r'bot_active')
botActive(r'bot_active'),
@JsonValue(r'escalated')
escalated(r'escalated'),
@JsonValue(r'staff_handling')
staffHandling(r'staff_handling'),
@JsonValue(r'closed')
closed(r'closed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ConversationDtoOutputStatusEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ConversationDtoOutputStateEnum {
@JsonValue(r'NEW')
NEW(r'NEW'),
@JsonValue(r'WANTS_TO_BOOK')
WANTS_TO_BOOK(r'WANTS_TO_BOOK'),
@JsonValue(r'COLLECTING_INFO')
COLLECTING_INFO(r'COLLECTING_INFO'),
@JsonValue(r'WAITLIST')
WAITLIST(r'WAITLIST'),
@JsonValue(r'AWAIT_PRICE_OFFER')
AWAIT_PRICE_OFFER(r'AWAIT_PRICE_OFFER'),
@JsonValue(r'AWAIT_HEALTH_NOTICE')
AWAIT_HEALTH_NOTICE(r'AWAIT_HEALTH_NOTICE'),
@JsonValue(r'AWAIT_PAYMENT')
AWAIT_PAYMENT(r'AWAIT_PAYMENT'),
@JsonValue(r'AWAIT_FINAL_CONFIRMATION')
AWAIT_FINAL_CONFIRMATION(r'AWAIT_FINAL_CONFIRMATION'),
@JsonValue(r'AWAITING_APPOINTMENT')
AWAITING_APPOINTMENT(r'AWAITING_APPOINTMENT'),
@JsonValue(r'PROJECT_IN_PROGRESS')
PROJECT_IN_PROGRESS(r'PROJECT_IN_PROGRESS'),
@JsonValue(r'AWAIT_NPS_SCORE')
AWAIT_NPS_SCORE(r'AWAIT_NPS_SCORE'),
@JsonValue(r'COMPLETED')
COMPLETED(r'COMPLETED'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ConversationDtoOutputStateEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ConversationDtoOutputLastMessageSenderEnum {
@JsonValue(r'customer')
customer(r'customer'),
@JsonValue(r'ai_bot')
aiBot(r'ai_bot'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ConversationDtoOutputLastMessageSenderEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ConversationDtoOutputBotTurnPhaseEnum {
@JsonValue(r'cooldown')
cooldown(r'cooldown'),
@JsonValue(r'typing')
typing(r'typing'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ConversationDtoOutputBotTurnPhaseEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ConversationDtoOutputControlEnum {
@JsonValue(r'bot')
bot(r'bot'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'paused')
paused(r'paused'),
@JsonValue(r'blocked')
blocked(r'blocked'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ConversationDtoOutputControlEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ConversationDtoOutputBotLevelOverrideEnum {
@JsonValue(r'off')
off(r'off'),
@JsonValue(r'supervised')
supervised(r'supervised'),
@JsonValue(r'free')
free(r'free'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ConversationDtoOutputBotLevelOverrideEnum(this.value);

final String value;

@override
String toString() => value;
}


