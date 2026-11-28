// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_appointment_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateAppointmentDto _$CreateAppointmentDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateAppointmentDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['customerId', 'startTime']);
  final val = CreateAppointmentDto(
    customerId: $checkedConvert('customerId', (v) => v as String),
    projectId: $checkedConvert('projectId', (v) => v as String?),
    staffId: $checkedConvert('staffId', (v) => v as String?),
    startTime: $checkedConvert('startTime', (v) => DateTime.parse(v as String)),
    durationMinutes: $checkedConvert(
      'durationMinutes',
      (v) => (v as num?)?.toInt(),
    ),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecodeNullable(
        _$CreateAppointmentDtoKindEnumEnumMap,
        v,
        unknownValue: CreateAppointmentDtoKindEnum.unknownDefaultOpenApi,
      ),
    ),
    tattooDescription: $checkedConvert(
      'tattooDescription',
      (v) => v as String?,
    ),
    priceMin: $checkedConvert('priceMin', (v) => (v as num?)?.toInt()),
    priceMax: $checkedConvert('priceMax', (v) => (v as num?)?.toInt()),
    depositAmount: $checkedConvert(
      'depositAmount',
      (v) => (v as num?)?.toInt(),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecodeNullable(
        _$CreateAppointmentDtoStatusEnumEnumMap,
        v,
        unknownValue: CreateAppointmentDtoStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    depositPaid: $checkedConvert('depositPaid', (v) => v as bool?),
    notes: $checkedConvert('notes', (v) => v as String?),
    allowException: $checkedConvert('allowException', (v) => v as bool?),
    leadName: $checkedConvert('leadName', (v) => v as String?),
    leadPhone: $checkedConvert('leadPhone', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CreateAppointmentDtoToJson(
  CreateAppointmentDto instance,
) => <String, dynamic>{
  'customerId': instance.customerId,
  'projectId': ?instance.projectId,
  'staffId': ?instance.staffId,
  'startTime': instance.startTime.toIso8601String(),
  'durationMinutes': ?instance.durationMinutes,
  'kind': ?_$CreateAppointmentDtoKindEnumEnumMap[instance.kind],
  'tattooDescription': ?instance.tattooDescription,
  'priceMin': ?instance.priceMin,
  'priceMax': ?instance.priceMax,
  'depositAmount': ?instance.depositAmount,
  'status': ?_$CreateAppointmentDtoStatusEnumEnumMap[instance.status],
  'depositPaid': ?instance.depositPaid,
  'notes': ?instance.notes,
  'allowException': ?instance.allowException,
  'leadName': ?instance.leadName,
  'leadPhone': ?instance.leadPhone,
};

const _$CreateAppointmentDtoKindEnumEnumMap = {
  CreateAppointmentDtoKindEnum.consultation: 'consultation',
  CreateAppointmentDtoKindEnum.session: 'session',
  CreateAppointmentDtoKindEnum.touchUp: 'touch_up',
  CreateAppointmentDtoKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CreateAppointmentDtoStatusEnumEnumMap = {
  CreateAppointmentDtoStatusEnum.pending: 'pending',
  CreateAppointmentDtoStatusEnum.confirmed: 'confirmed',
  CreateAppointmentDtoStatusEnum.cancelled: 'cancelled',
  CreateAppointmentDtoStatusEnum.completed: 'completed',
  CreateAppointmentDtoStatusEnum.noShow: 'no_show',
  CreateAppointmentDtoStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
