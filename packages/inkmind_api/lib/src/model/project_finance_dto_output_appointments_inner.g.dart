// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_finance_dto_output_appointments_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectFinanceDtoOutputAppointmentsInner
_$ProjectFinanceDtoOutputAppointmentsInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProjectFinanceDtoOutputAppointmentsInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'kind',
          'status',
          'startTime',
          'finalPrice',
          'chargeWaived',
        ],
      );
      final val = ProjectFinanceDtoOutputAppointmentsInner(
        id: $checkedConvert('id', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(
            _$ProjectFinanceDtoOutputAppointmentsInnerKindEnumEnumMap,
            v,
            unknownValue: ProjectFinanceDtoOutputAppointmentsInnerKindEnum
                .unknownDefaultOpenApi,
          ),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$ProjectFinanceDtoOutputAppointmentsInnerStatusEnumEnumMap,
            v,
            unknownValue: ProjectFinanceDtoOutputAppointmentsInnerStatusEnum
                .unknownDefaultOpenApi,
          ),
        ),
        startTime: $checkedConvert(
          'startTime',
          (v) => DateTime.parse(v as String),
        ),
        finalPrice: $checkedConvert('finalPrice', (v) => (v as num?)?.toInt()),
        chargeWaived: $checkedConvert('chargeWaived', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ProjectFinanceDtoOutputAppointmentsInnerToJson(
  ProjectFinanceDtoOutputAppointmentsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind':
      _$ProjectFinanceDtoOutputAppointmentsInnerKindEnumEnumMap[instance.kind]!,
  'status':
      _$ProjectFinanceDtoOutputAppointmentsInnerStatusEnumEnumMap[instance
          .status]!,
  'startTime': instance.startTime.toIso8601String(),
  'finalPrice': instance.finalPrice,
  'chargeWaived': instance.chargeWaived,
};

const _$ProjectFinanceDtoOutputAppointmentsInnerKindEnumEnumMap = {
  ProjectFinanceDtoOutputAppointmentsInnerKindEnum.consultation: 'consultation',
  ProjectFinanceDtoOutputAppointmentsInnerKindEnum.session: 'session',
  ProjectFinanceDtoOutputAppointmentsInnerKindEnum.touchUp: 'touch_up',
  ProjectFinanceDtoOutputAppointmentsInnerKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ProjectFinanceDtoOutputAppointmentsInnerStatusEnumEnumMap = {
  ProjectFinanceDtoOutputAppointmentsInnerStatusEnum.pending: 'pending',
  ProjectFinanceDtoOutputAppointmentsInnerStatusEnum.confirmed: 'confirmed',
  ProjectFinanceDtoOutputAppointmentsInnerStatusEnum.cancelled: 'cancelled',
  ProjectFinanceDtoOutputAppointmentsInnerStatusEnum.completed: 'completed',
  ProjectFinanceDtoOutputAppointmentsInnerStatusEnum.noShow: 'no_show',
  ProjectFinanceDtoOutputAppointmentsInnerStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
