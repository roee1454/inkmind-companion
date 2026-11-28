// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LeadDtoOutput _$LeadDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LeadDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'conversationId',
      'name',
      'phone',
      'stage',
      'source',
      'assignedStaffId',
      'createdAt',
      'updatedAt',
    ],
  );
  final val = LeadDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    conversationId: $checkedConvert('conversationId', (v) => v as String?),
    name: $checkedConvert('name', (v) => v as String?),
    phone: $checkedConvert('phone', (v) => v as String),
    stage: $checkedConvert(
      'stage',
      (v) => $enumDecode(
        _$LeadDtoOutputStageEnumEnumMap,
        v,
        unknownValue: LeadDtoOutputStageEnum.unknownDefaultOpenApi,
      ),
    ),
    source_: $checkedConvert('source', (v) => v as String?),
    assignedStaffId: $checkedConvert('assignedStaffId', (v) => v as String?),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$LeadDtoOutputToJson(LeadDtoOutput instance) =>
    <String, dynamic>{
      'id': instance.id,
      'conversationId': instance.conversationId,
      'name': instance.name,
      'phone': instance.phone,
      'stage': _$LeadDtoOutputStageEnumEnumMap[instance.stage]!,
      'source': instance.source_,
      'assignedStaffId': instance.assignedStaffId,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$LeadDtoOutputStageEnumEnumMap = {
  LeadDtoOutputStageEnum.NEW: 'NEW',
  LeadDtoOutputStageEnum.WANTS_TO_BOOK: 'WANTS_TO_BOOK',
  LeadDtoOutputStageEnum.COLLECTING_INFO: 'COLLECTING_INFO',
  LeadDtoOutputStageEnum.WAITLIST: 'WAITLIST',
  LeadDtoOutputStageEnum.AWAIT_PRICE_OFFER: 'AWAIT_PRICE_OFFER',
  LeadDtoOutputStageEnum.AWAIT_HEALTH_NOTICE: 'AWAIT_HEALTH_NOTICE',
  LeadDtoOutputStageEnum.AWAIT_PAYMENT: 'AWAIT_PAYMENT',
  LeadDtoOutputStageEnum.AWAIT_FINAL_CONFIRMATION: 'AWAIT_FINAL_CONFIRMATION',
  LeadDtoOutputStageEnum.AWAITING_APPOINTMENT: 'AWAITING_APPOINTMENT',
  LeadDtoOutputStageEnum.PROJECT_IN_PROGRESS: 'PROJECT_IN_PROGRESS',
  LeadDtoOutputStageEnum.AWAIT_NPS_SCORE: 'AWAIT_NPS_SCORE',
  LeadDtoOutputStageEnum.COMPLETED: 'COMPLETED',
  LeadDtoOutputStageEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
