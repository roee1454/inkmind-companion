//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner_customer_blacklist.dart';
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner_reference_images_inner.dart';
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner_details.dart';
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner_health_answers_inner.dart';
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner_estimate.dart';
import 'package:json_annotation/json_annotation.dart';

part 'bot_cards_dto_output_cards_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardsDtoOutputCardsInner {
  /// Returns a new [BotCardsDtoOutputCardsInner] instance.
  BotCardsDtoOutputCardsInner({

    required  this.kind,

    required  this.entityId,

    required  this.customerId,

    required  this.conversationId,

    required  this.customerName,

    required  this.customerBlacklist,

    required  this.participant,

    required  this.since,

    required  this.actions,

    required  this.appointmentKind,

    required  this.artistName,

    required  this.start,

    required  this.details,

    required  this.amount,

    required  this.receiptUrl,

    required  this.referenceImages,

    required  this.flagged,

    required  this.healthAnswers,

     this.estimate,
  });

  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardsDtoOutputCardsInnerKindEnum.unknownDefaultOpenApi,
  )


  final BotCardsDtoOutputCardsInnerKindEnum kind;



  @JsonKey(
    
    name: r'entityId',
    required: true,
    includeIfNull: false,
  )


  final String entityId;



  @JsonKey(
    
    name: r'customerId',
    required: true,
    includeIfNull: false,
  )


  final String customerId;



  @JsonKey(
    
    name: r'conversationId',
    required: true,
    includeIfNull: true,
  )


  final String? conversationId;



  @JsonKey(
    
    name: r'customerName',
    required: true,
    includeIfNull: true,
  )


  final String? customerName;



  @JsonKey(
    
    name: r'customerBlacklist',
    required: true,
    includeIfNull: true,
  )


  final BotCardsDtoOutputCardsInnerCustomerBlacklist? customerBlacklist;



  @JsonKey(
    
    name: r'participant',
    required: true,
    includeIfNull: true,
  )


  final String? participant;



  @JsonKey(
    
    name: r'since',
    required: true,
    includeIfNull: false,
  )


  final DateTime since;



  @JsonKey(
    
    name: r'actions',
    required: true,
    includeIfNull: false,
  )


  final List<String> actions;



  @JsonKey(
    
    name: r'appointmentKind',
    required: true,
    includeIfNull: true,
  unknownEnumValue: BotCardsDtoOutputCardsInnerAppointmentKindEnum.unknownDefaultOpenApi,
  )


  final BotCardsDtoOutputCardsInnerAppointmentKindEnum? appointmentKind;



  @JsonKey(
    
    name: r'artistName',
    required: true,
    includeIfNull: true,
  )


  final String? artistName;



  @JsonKey(
    
    name: r'start',
    required: true,
    includeIfNull: true,
  )


  final DateTime? start;



  @JsonKey(
    
    name: r'details',
    required: true,
    includeIfNull: true,
  )


  final BotCardsDtoOutputCardsInnerDetails? details;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: true,
  )


  final int? amount;



  @JsonKey(
    
    name: r'receiptUrl',
    required: true,
    includeIfNull: true,
  )


  final String? receiptUrl;



  @JsonKey(
    
    name: r'referenceImages',
    required: true,
    includeIfNull: false,
  )


  final List<BotCardsDtoOutputCardsInnerReferenceImagesInner> referenceImages;



  @JsonKey(
    
    name: r'flagged',
    required: true,
    includeIfNull: true,
  )


  final bool? flagged;



  @JsonKey(
    
    name: r'healthAnswers',
    required: true,
    includeIfNull: false,
  )


  final List<BotCardsDtoOutputCardsInnerHealthAnswersInner> healthAnswers;



          // absent from a server older than this client
  @JsonKey(
    
    name: r'estimate',
    required: false,
    includeIfNull: false,
  )


  final BotCardsDtoOutputCardsInnerEstimate? estimate;




    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardsDtoOutputCardsInner &&
      other.kind == kind &&
      other.entityId == entityId &&
      other.customerId == customerId &&
      other.conversationId == conversationId &&
      other.customerName == customerName &&
      other.customerBlacklist == customerBlacklist &&
      other.participant == participant &&
      other.since == since &&
      other.actions == actions &&
      other.appointmentKind == appointmentKind &&
      other.artistName == artistName &&
      other.start == start &&
      other.details == details &&
      other.amount == amount &&
      other.receiptUrl == receiptUrl &&
      other.referenceImages == referenceImages &&
      other.flagged == flagged &&
      other.healthAnswers == healthAnswers &&
      other.estimate == estimate;

    @override
    int get hashCode =>
        kind.hashCode +
        entityId.hashCode +
        customerId.hashCode +
        (conversationId == null ? 0 : conversationId.hashCode) +
        (customerName == null ? 0 : customerName.hashCode) +
        (customerBlacklist == null ? 0 : customerBlacklist.hashCode) +
        (participant == null ? 0 : participant.hashCode) +
        since.hashCode +
        actions.hashCode +
        (appointmentKind == null ? 0 : appointmentKind.hashCode) +
        (artistName == null ? 0 : artistName.hashCode) +
        (start == null ? 0 : start.hashCode) +
        (details == null ? 0 : details.hashCode) +
        (amount == null ? 0 : amount.hashCode) +
        (receiptUrl == null ? 0 : receiptUrl.hashCode) +
        referenceImages.hashCode +
        (flagged == null ? 0 : flagged.hashCode) +
        healthAnswers.hashCode +
        (estimate == null ? 0 : estimate.hashCode);

  factory BotCardsDtoOutputCardsInner.fromJson(Map<String, dynamic> json) => _$BotCardsDtoOutputCardsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardsDtoOutputCardsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardsDtoOutputCardsInnerKindEnum {
@JsonValue(r'estimate')
estimate(r'estimate'),
@JsonValue(r'approval')
approval(r'approval'),
@JsonValue(r'proof')
proof(r'proof'),
@JsonValue(r'health_form')
healthForm(r'health_form'),
@JsonValue(r'settlement')
settlement(r'settlement'),
@JsonValue(r'arrival')
arrival(r'arrival'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardsDtoOutputCardsInnerKindEnum(this.value);

final String value;

@override
String toString() => value;
}



enum BotCardsDtoOutputCardsInnerAppointmentKindEnum {
@JsonValue(r'consultation')
consultation(r'consultation'),
@JsonValue(r'session')
session(r'session'),
@JsonValue(r'touch_up')
touchUp(r'touch_up'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardsDtoOutputCardsInnerAppointmentKindEnum(this.value);

final String value;

@override
String toString() => value;
}


