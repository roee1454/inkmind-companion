// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_cards_dto_output_cards_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardsDtoOutputCardsInner _$BotCardsDtoOutputCardsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardsDtoOutputCardsInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'kind',
      'entityId',
      'customerId',
      'conversationId',
      'customerName',
      'customerBlacklist',
      'participant',
      'since',
      'actions',
      'appointmentKind',
      'artistName',
      'start',
      'details',
      'amount',
      'receiptUrl',
      'referenceImages',
      'flagged',
      'healthAnswers',
    ],
  );
  final val = BotCardsDtoOutputCardsInner(
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(
        _$BotCardsDtoOutputCardsInnerKindEnumEnumMap,
        v,
        unknownValue: BotCardsDtoOutputCardsInnerKindEnum.unknownDefaultOpenApi,
      ),
    ),
    entityId: $checkedConvert('entityId', (v) => v as String),
    customerId: $checkedConvert('customerId', (v) => v as String),
    conversationId: $checkedConvert('conversationId', (v) => v as String?),
    customerName: $checkedConvert('customerName', (v) => v as String?),
    customerBlacklist: $checkedConvert(
      'customerBlacklist',
      (v) => v == null
          ? null
          : BotCardsDtoOutputCardsInnerCustomerBlacklist.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
    participant: $checkedConvert('participant', (v) => v as String?),
    since: $checkedConvert('since', (v) => DateTime.parse(v as String)),
    actions: $checkedConvert(
      'actions',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    appointmentKind: $checkedConvert(
      'appointmentKind',
      (v) => $enumDecodeNullable(
        _$BotCardsDtoOutputCardsInnerAppointmentKindEnumEnumMap,
        v,
        unknownValue: BotCardsDtoOutputCardsInnerAppointmentKindEnum
            .unknownDefaultOpenApi,
      ),
    ),
    artistName: $checkedConvert('artistName', (v) => v as String?),
    start: $checkedConvert(
      'start',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    details: $checkedConvert(
      'details',
      (v) => v == null
          ? null
          : BotCardsDtoOutputCardsInnerDetails.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
    amount: $checkedConvert('amount', (v) => (v as num?)?.toInt()),
    receiptUrl: $checkedConvert('receiptUrl', (v) => v as String?),
    referenceImages: $checkedConvert(
      'referenceImages',
      (v) => (v as List<dynamic>)
          .map(
            (e) => BotCardsDtoOutputCardsInnerReferenceImagesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    flagged: $checkedConvert('flagged', (v) => v as bool?),
    healthAnswers: $checkedConvert(
      'healthAnswers',
      (v) => (v as List<dynamic>)
          .map(
            (e) => BotCardsDtoOutputCardsInnerHealthAnswersInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    estimate: $checkedConvert(
      'estimate',
      (v) => v == null
          ? null
          : BotCardsDtoOutputCardsInnerEstimate.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardsDtoOutputCardsInnerToJson(
  BotCardsDtoOutputCardsInner instance,
) => <String, dynamic>{
  'kind': _$BotCardsDtoOutputCardsInnerKindEnumEnumMap[instance.kind]!,
  'entityId': instance.entityId,
  'customerId': instance.customerId,
  'conversationId': instance.conversationId,
  'customerName': instance.customerName,
  'customerBlacklist': instance.customerBlacklist?.toJson(),
  'participant': instance.participant,
  'since': instance.since.toIso8601String(),
  'actions': instance.actions,
  'appointmentKind':
      _$BotCardsDtoOutputCardsInnerAppointmentKindEnumEnumMap[instance
          .appointmentKind],
  'artistName': instance.artistName,
  'start': instance.start?.toIso8601String(),
  'details': instance.details?.toJson(),
  'amount': instance.amount,
  'receiptUrl': instance.receiptUrl,
  'referenceImages': instance.referenceImages.map((e) => e.toJson()).toList(),
  'flagged': instance.flagged,
  'healthAnswers': instance.healthAnswers.map((e) => e.toJson()).toList(),
  'estimate': ?instance.estimate?.toJson(),
};

const _$BotCardsDtoOutputCardsInnerKindEnumEnumMap = {
  BotCardsDtoOutputCardsInnerKindEnum.estimate: 'estimate',
  BotCardsDtoOutputCardsInnerKindEnum.approval: 'approval',
  BotCardsDtoOutputCardsInnerKindEnum.proof: 'proof',
  BotCardsDtoOutputCardsInnerKindEnum.healthForm: 'health_form',
  BotCardsDtoOutputCardsInnerKindEnum.settlement: 'settlement',
  BotCardsDtoOutputCardsInnerKindEnum.arrival: 'arrival',
  BotCardsDtoOutputCardsInnerKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$BotCardsDtoOutputCardsInnerAppointmentKindEnumEnumMap = {
  BotCardsDtoOutputCardsInnerAppointmentKindEnum.consultation: 'consultation',
  BotCardsDtoOutputCardsInnerAppointmentKindEnum.session: 'session',
  BotCardsDtoOutputCardsInnerAppointmentKindEnum.touchUp: 'touch_up',
  BotCardsDtoOutputCardsInnerAppointmentKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
