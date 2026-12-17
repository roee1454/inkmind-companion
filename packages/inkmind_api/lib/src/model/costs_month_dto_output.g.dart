// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'costs_month_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostsMonthDtoOutput _$CostsMonthDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CostsMonthDtoOutput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'month',
          'currency',
          'daysInMonth',
          'today',
          'elapsedDays',
          'total',
          'providers',
          'exchangeRate',
          'settings',
        ],
      );
      final val = CostsMonthDtoOutput(
        month: $checkedConvert('month', (v) => v as String),
        currency: $checkedConvert('currency', (v) => v as String),
        daysInMonth: $checkedConvert('daysInMonth', (v) => (v as num).toInt()),
        today: $checkedConvert('today', (v) => (v as num?)?.toInt()),
        elapsedDays: $checkedConvert('elapsedDays', (v) => v as num),
        total: $checkedConvert(
          'total',
          (v) => CostsMonthDtoOutputTotal.fromJson(v as Map<String, dynamic>),
        ),
        providers: $checkedConvert(
          'providers',
          (v) => (v as List<dynamic>)
              .map(
                (e) => CostsMonthDtoOutputProvidersInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        exchangeRate: $checkedConvert(
          'exchangeRate',
          (v) => v == null
              ? null
              : CostsMonthDtoOutputExchangeRate.fromJson(
                  v as Map<String, dynamic>,
                ),
        ),
        settings: $checkedConvert(
          'settings',
          (v) =>
              CostsMonthDtoOutputSettings.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CostsMonthDtoOutputToJson(
  CostsMonthDtoOutput instance,
) => <String, dynamic>{
  'month': instance.month,
  'currency': instance.currency,
  'daysInMonth': instance.daysInMonth,
  'today': instance.today,
  'elapsedDays': instance.elapsedDays,
  'total': instance.total.toJson(),
  'providers': instance.providers.map((e) => e.toJson()).toList(),
  'exchangeRate': instance.exchangeRate?.toJson(),
  'settings': instance.settings.toJson(),
};
