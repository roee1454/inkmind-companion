// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_appointment_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateAppointmentDto _$UpdateAppointmentDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateAppointmentDto', json, ($checkedConvert) {
  final val = UpdateAppointmentDto(
    customerId: $checkedConvert('customerId', (v) => v as String?),
    staffId: $checkedConvert('staffId', (v) => v as String?),
    startTime: $checkedConvert(
      'startTime',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    durationMinutes: $checkedConvert(
      'durationMinutes',
      (v) => (v as num?)?.toInt(),
    ),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecodeNullable(
        _$UpdateAppointmentDtoKindEnumEnumMap,
        v,
        unknownValue: UpdateAppointmentDtoKindEnum.unknownDefaultOpenApi,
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
        _$UpdateAppointmentDtoStatusEnumEnumMap,
        v,
        unknownValue: UpdateAppointmentDtoStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    depositPaid: $checkedConvert('depositPaid', (v) => v as bool?),
    notes: $checkedConvert('notes', (v) => v as String?),
    allowException: $checkedConvert('allowException', (v) => v as bool?),
    leadName: $checkedConvert('leadName', (v) => v as String?),
    leadPhone: $checkedConvert('leadPhone', (v) => v as String?),
    healthDeclarationSigned: $checkedConvert(
      'healthDeclarationSigned',
      (v) => v as bool?,
    ),
    healthDeclarationDate: $checkedConvert(
      'healthDeclarationDate',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    healthDeclarationFileUrl: $checkedConvert(
      'healthDeclarationFileUrl',
      (v) => v as String?,
    ),
    notifyCustomer: $checkedConvert('notifyCustomer', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$UpdateAppointmentDtoToJson(
  UpdateAppointmentDto instance,
) => <String, dynamic>{
  'customerId': ?instance.customerId,
  'staffId': ?instance.staffId,
  'startTime': ?instance.startTime?.toIso8601String(),
  'durationMinutes': ?instance.durationMinutes,
  'kind': ?_$UpdateAppointmentDtoKindEnumEnumMap[instance.kind],
  'tattooDescription': ?instance.tattooDescription,
  'priceMin': ?instance.priceMin,
  'priceMax': ?instance.priceMax,
  'depositAmount': ?instance.depositAmount,
  'status': ?_$UpdateAppointmentDtoStatusEnumEnumMap[instance.status],
  'depositPaid': ?instance.depositPaid,
  'notes': ?instance.notes,
  'allowException': ?instance.allowException,
  'leadName': ?instance.leadName,
  'leadPhone': ?instance.leadPhone,
  'healthDeclarationSigned': ?instance.healthDeclarationSigned,
  'healthDeclarationDate': ?instance.healthDeclarationDate?.toIso8601String(),
  'healthDeclarationFileUrl': ?instance.healthDeclarationFileUrl,
  'notifyCustomer': ?instance.notifyCustomer,
};

const _$UpdateAppointmentDtoKindEnumEnumMap = {
  UpdateAppointmentDtoKindEnum.consultation: 'consultation',
  UpdateAppointmentDtoKindEnum.session: 'session',
  UpdateAppointmentDtoKindEnum.touchUp: 'touch_up',
  UpdateAppointmentDtoKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$UpdateAppointmentDtoStatusEnumEnumMap = {
  UpdateAppointmentDtoStatusEnum.pending: 'pending',
  UpdateAppointmentDtoStatusEnum.confirmed: 'confirmed',
  UpdateAppointmentDtoStatusEnum.cancelled: 'cancelled',
  UpdateAppointmentDtoStatusEnum.completed: 'completed',
  UpdateAppointmentDtoStatusEnum.noShow: 'no_show',
  UpdateAppointmentDtoStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
