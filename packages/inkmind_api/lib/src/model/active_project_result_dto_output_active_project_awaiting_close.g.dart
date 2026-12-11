// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_project_result_dto_output_active_project_awaiting_close.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActiveProjectResultDtoOutputActiveProjectAwaitingClose
_$ActiveProjectResultDtoOutputActiveProjectAwaitingCloseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ActiveProjectResultDtoOutputActiveProjectAwaitingClose',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'appointmentId',
        'kind',
        'startTime',
        'sessionNumber',
      ],
    );
    final val = ActiveProjectResultDtoOutputActiveProjectAwaitingClose(
      appointmentId: $checkedConvert('appointmentId', (v) => v as String),
      kind: $checkedConvert(
        'kind',
        (v) => $enumDecode(
          _$ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnumEnumMap,
          v,
          unknownValue:
              ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnum
                  .unknownDefaultOpenApi,
        ),
      ),
      startTime: $checkedConvert(
        'startTime',
        (v) => DateTime.parse(v as String),
      ),
      sessionNumber: $checkedConvert(
        'sessionNumber',
        (v) => (v as num?)?.toInt(),
      ),
    );
    return val;
  },
);

Map<String, dynamic>
_$ActiveProjectResultDtoOutputActiveProjectAwaitingCloseToJson(
  ActiveProjectResultDtoOutputActiveProjectAwaitingClose instance,
) => <String, dynamic>{
  'appointmentId': instance.appointmentId,
  'kind':
      _$ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnumEnumMap[instance
          .kind]!,
  'startTime': instance.startTime.toIso8601String(),
  'sessionNumber': instance.sessionNumber,
};

const _$ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnumEnumMap =
    {
      ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnum
              .consultation:
          'consultation',
      ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnum.session:
          'session',
      ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnum.touchUp:
          'touch_up',
      ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnum
              .unknownDefaultOpenApi:
          'unknown_default_open_api',
    };
