// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mark_lost_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MarkLostDto _$MarkLostDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MarkLostDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['reason']);
      final val = MarkLostDto(
        reason: $checkedConvert(
          'reason',
          (v) => $enumDecode(
            _$MarkLostDtoReasonEnumEnumMap,
            v,
            unknownValue: MarkLostDtoReasonEnum.unknownDefaultOpenApi,
          ),
        ),
        note: $checkedConvert('note', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MarkLostDtoToJson(MarkLostDto instance) =>
    <String, dynamic>{
      'reason': _$MarkLostDtoReasonEnumEnumMap[instance.reason]!,
      'note': ?instance.note,
    };

const _$MarkLostDtoReasonEnumEnumMap = {
  MarkLostDtoReasonEnum.price: 'price',
  MarkLostDtoReasonEnum.noResponse: 'no_response',
  MarkLostDtoReasonEnum.choseOtherStudio: 'chose_other_studio',
  MarkLostDtoReasonEnum.customerCancelled: 'customer_cancelled',
  MarkLostDtoReasonEnum.noShow: 'no_show',
  MarkLostDtoReasonEnum.other: 'other',
  MarkLostDtoReasonEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
