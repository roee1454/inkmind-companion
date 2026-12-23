// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_dto_output_stops_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsDtoOutputStopsInner _$AnalyticsDtoOutputStopsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsDtoOutputStopsInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['stop', 'count']);
  final val = AnalyticsDtoOutputStopsInner(
    stop: $checkedConvert(
      'stop',
      (v) => $enumDecode(
        _$AnalyticsDtoOutputStopsInnerStopEnumEnumMap,
        v,
        unknownValue:
            AnalyticsDtoOutputStopsInnerStopEnum.unknownDefaultOpenApi,
      ),
    ),
    count: $checkedConvert('count', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AnalyticsDtoOutputStopsInnerToJson(
  AnalyticsDtoOutputStopsInner instance,
) => <String, dynamic>{
  'stop': _$AnalyticsDtoOutputStopsInnerStopEnumEnumMap[instance.stop]!,
  'count': instance.count,
};

const _$AnalyticsDtoOutputStopsInnerStopEnumEnumMap = {
  AnalyticsDtoOutputStopsInnerStopEnum.noRequest: 'no_request',
  AnalyticsDtoOutputStopsInnerStopEnum.choosing: 'choosing',
  AnalyticsDtoOutputStopsInnerStopEnum.details: 'details',
  AnalyticsDtoOutputStopsInnerStopEnum.choosingSlot: 'choosing_slot',
  AnalyticsDtoOutputStopsInnerStopEnum.leftWaiting: 'left_waiting',
  AnalyticsDtoOutputStopsInnerStopEnum.hold: 'hold',
  AnalyticsDtoOutputStopsInnerStopEnum.cancelled: 'cancelled',
  AnalyticsDtoOutputStopsInnerStopEnum.waitingStudio: 'waiting_studio',
  AnalyticsDtoOutputStopsInnerStopEnum.inProgress: 'in_progress',
  AnalyticsDtoOutputStopsInnerStopEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
