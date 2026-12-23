// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blacklist_customer_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlacklistCustomerDto _$BlacklistCustomerDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BlacklistCustomerDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['reason']);
  final val = BlacklistCustomerDto(
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecode(
        _$BlacklistCustomerDtoReasonEnumEnumMap,
        v,
        unknownValue: BlacklistCustomerDtoReasonEnum.unknownDefaultOpenApi,
      ),
    ),
    note: $checkedConvert('note', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$BlacklistCustomerDtoToJson(
  BlacklistCustomerDto instance,
) => <String, dynamic>{
  'reason': _$BlacklistCustomerDtoReasonEnumEnumMap[instance.reason]!,
  'note': ?instance.note,
};

const _$BlacklistCustomerDtoReasonEnumEnumMap = {
  BlacklistCustomerDtoReasonEnum.noShow: 'no_show',
  BlacklistCustomerDtoReasonEnum.abusive: 'abusive',
  BlacklistCustomerDtoReasonEnum.unpleasant: 'unpleasant',
  BlacklistCustomerDtoReasonEnum.other: 'other',
  BlacklistCustomerDtoReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
