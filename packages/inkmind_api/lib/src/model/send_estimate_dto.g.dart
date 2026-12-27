// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_estimate_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendEstimateDto _$SendEstimateDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SendEstimateDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'priceMin',
          'priceMax',
          'durationMinutes',
          'deposit',
        ],
      );
      final val = SendEstimateDto(
        priceMin: $checkedConvert('priceMin', (v) => (v as num).toInt()),
        priceMax: $checkedConvert('priceMax', (v) => (v as num).toInt()),
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num).toInt(),
        ),
        sessions: $checkedConvert('sessions', (v) => (v as num?)?.toInt() ?? 1),
        deposit: $checkedConvert('deposit', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$SendEstimateDtoToJson(SendEstimateDto instance) =>
    <String, dynamic>{
      'priceMin': instance.priceMin,
      'priceMax': instance.priceMax,
      'durationMinutes': instance.durationMinutes,
      'sessions': ?instance.sessions,
      'deposit': instance.deposit,
    };
