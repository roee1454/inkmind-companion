// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'setup_dto_output_steps_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SetupDtoOutputStepsInner _$SetupDtoOutputStepsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SetupDtoOutputStepsInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'stage', 'done', 'dismissed']);
  final val = SetupDtoOutputStepsInner(
    id: $checkedConvert(
      'id',
      (v) => $enumDecode(
        _$SetupDtoOutputStepsInnerIdEnumEnumMap,
        v,
        unknownValue: SetupDtoOutputStepsInnerIdEnum.unknownDefaultOpenApi,
      ),
    ),
    stage: $checkedConvert('stage', (v) => (v as num).toInt()),
    done: $checkedConvert('done', (v) => v as bool),
    dismissed: $checkedConvert('dismissed', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$SetupDtoOutputStepsInnerToJson(
  SetupDtoOutputStepsInner instance,
) => <String, dynamic>{
  'id': _$SetupDtoOutputStepsInnerIdEnumEnumMap[instance.id]!,
  'stage': instance.stage,
  'done': instance.done,
  'dismissed': instance.dismissed,
};

const _$SetupDtoOutputStepsInnerIdEnumEnumMap = {
  SetupDtoOutputStepsInnerIdEnum.whatsapp: 'whatsapp',
  SetupDtoOutputStepsInnerIdEnum.workHours: 'work_hours',
  SetupDtoOutputStepsInnerIdEnum.googleCalendar: 'google_calendar',
  SetupDtoOutputStepsInnerIdEnum.payment: 'payment',
  SetupDtoOutputStepsInnerIdEnum.faq: 'faq',
  SetupDtoOutputStepsInnerIdEnum.healthForm: 'health_form',
  SetupDtoOutputStepsInnerIdEnum.policies: 'policies',
  SetupDtoOutputStepsInnerIdEnum.closures: 'closures',
  SetupDtoOutputStepsInnerIdEnum.portfolio: 'portfolio',
  SetupDtoOutputStepsInnerIdEnum.pastChats: 'past_chats',
  SetupDtoOutputStepsInnerIdEnum.team: 'team',
  SetupDtoOutputStepsInnerIdEnum.notifications: 'notifications',
  SetupDtoOutputStepsInnerIdEnum.reviewLink: 'review_link',
  SetupDtoOutputStepsInnerIdEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
