// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_with_template_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StartWithTemplateDto _$StartWithTemplateDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StartWithTemplateDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['templateName']);
  final val = StartWithTemplateDto(
    templateName: $checkedConvert('templateName', (v) => v as String),
    languageCode: $checkedConvert('languageCode', (v) => v as String?),
    parameters: $checkedConvert(
      'parameters',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
    ),
    renderedBody: $checkedConvert('renderedBody', (v) => v as String?),
    customerId: $checkedConvert('customerId', (v) => v as String?),
    phone: $checkedConvert('phone', (v) => v as String?),
    customerName: $checkedConvert('customerName', (v) => v as String?),
    initialStatus: $checkedConvert(
      'initialStatus',
      (v) => $enumDecodeNullable(
        _$StartWithTemplateDtoInitialStatusEnumEnumMap,
        v,
        unknownValue:
            StartWithTemplateDtoInitialStatusEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$StartWithTemplateDtoToJson(
  StartWithTemplateDto instance,
) => <String, dynamic>{
  'templateName': instance.templateName,
  'languageCode': ?instance.languageCode,
  'parameters': ?instance.parameters,
  'renderedBody': ?instance.renderedBody,
  'customerId': ?instance.customerId,
  'phone': ?instance.phone,
  'customerName': ?instance.customerName,
  'initialStatus':
      ?_$StartWithTemplateDtoInitialStatusEnumEnumMap[instance.initialStatus],
};

const _$StartWithTemplateDtoInitialStatusEnumEnumMap = {
  StartWithTemplateDtoInitialStatusEnum.botActive: 'bot_active',
  StartWithTemplateDtoInitialStatusEnum.staffHandling: 'staff_handling',
  StartWithTemplateDtoInitialStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
