// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cost_settings_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostSettingsDto _$CostSettingsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CostSettingsDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'claudeBudget',
          'whatsappBudget',
          'usdRate',
          'usdRateAuto',
          'groqPaidPlan',
        ],
      );
      final val = CostSettingsDto(
        claudeBudget: $checkedConvert(
          'claudeBudget',
          (v) => (v as num).toInt(),
        ),
        whatsappBudget: $checkedConvert(
          'whatsappBudget',
          (v) => (v as num).toInt(),
        ),
        usdRate: $checkedConvert('usdRate', (v) => v as num),
        usdRateAuto: $checkedConvert('usdRateAuto', (v) => v as bool),
        groqPaidPlan: $checkedConvert('groqPaidPlan', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$CostSettingsDtoToJson(CostSettingsDto instance) =>
    <String, dynamic>{
      'claudeBudget': instance.claudeBudget,
      'whatsappBudget': instance.whatsappBudget,
      'usdRate': instance.usdRate,
      'usdRateAuto': instance.usdRateAuto,
      'groqPaidPlan': instance.groqPaidPlan,
    };
