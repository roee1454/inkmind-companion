// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'costs_month_dto_output_providers_inner_error.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostsMonthDtoOutputProvidersInnerError
_$CostsMonthDtoOutputProvidersInnerErrorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CostsMonthDtoOutputProvidersInnerError', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['code', 'message']);
      final val = CostsMonthDtoOutputProvidersInnerError(
        code: $checkedConvert(
          'code',
          (v) => $enumDecode(
            _$CostsMonthDtoOutputProvidersInnerErrorCodeEnumEnumMap,
            v,
            unknownValue: CostsMonthDtoOutputProvidersInnerErrorCodeEnum
                .unknownDefaultOpenApi,
          ),
        ),
        message: $checkedConvert('message', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CostsMonthDtoOutputProvidersInnerErrorToJson(
  CostsMonthDtoOutputProvidersInnerError instance,
) => <String, dynamic>{
  'code':
      _$CostsMonthDtoOutputProvidersInnerErrorCodeEnumEnumMap[instance.code]!,
  'message': instance.message,
};

const _$CostsMonthDtoOutputProvidersInnerErrorCodeEnumEnumMap = {
  CostsMonthDtoOutputProvidersInnerErrorCodeEnum.unauthorized: 'unauthorized',
  CostsMonthDtoOutputProvidersInnerErrorCodeEnum.failed: 'failed',
  CostsMonthDtoOutputProvidersInnerErrorCodeEnum.currency: 'currency',
  CostsMonthDtoOutputProvidersInnerErrorCodeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
