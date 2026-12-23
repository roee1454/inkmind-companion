// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_dto_output_blacklist.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerDtoOutputBlacklist _$CustomerDtoOutputBlacklistFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerDtoOutputBlacklist', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'reason',
      'note',
      'since',
      'by',
      'staffId',
      'staffName',
    ],
  );
  final val = CustomerDtoOutputBlacklist(
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecode(
        _$CustomerDtoOutputBlacklistReasonEnumEnumMap,
        v,
        unknownValue:
            CustomerDtoOutputBlacklistReasonEnum.unknownDefaultOpenApi,
      ),
    ),
    note: $checkedConvert('note', (v) => v as String?),
    since: $checkedConvert('since', (v) => DateTime.parse(v as String)),
    by: $checkedConvert(
      'by',
      (v) => $enumDecode(
        _$CustomerDtoOutputBlacklistByEnumEnumMap,
        v,
        unknownValue: CustomerDtoOutputBlacklistByEnum.unknownDefaultOpenApi,
      ),
    ),
    staffId: $checkedConvert('staffId', (v) => v as String?),
    staffName: $checkedConvert('staffName', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CustomerDtoOutputBlacklistToJson(
  CustomerDtoOutputBlacklist instance,
) => <String, dynamic>{
  'reason': _$CustomerDtoOutputBlacklistReasonEnumEnumMap[instance.reason]!,
  'note': instance.note,
  'since': instance.since.toIso8601String(),
  'by': _$CustomerDtoOutputBlacklistByEnumEnumMap[instance.by]!,
  'staffId': instance.staffId,
  'staffName': instance.staffName,
};

const _$CustomerDtoOutputBlacklistReasonEnumEnumMap = {
  CustomerDtoOutputBlacklistReasonEnum.noShow: 'no_show',
  CustomerDtoOutputBlacklistReasonEnum.abusive: 'abusive',
  CustomerDtoOutputBlacklistReasonEnum.unpleasant: 'unpleasant',
  CustomerDtoOutputBlacklistReasonEnum.other: 'other',
  CustomerDtoOutputBlacklistReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CustomerDtoOutputBlacklistByEnumEnumMap = {
  CustomerDtoOutputBlacklistByEnum.staff: 'staff',
  CustomerDtoOutputBlacklistByEnum.bot: 'bot',
  CustomerDtoOutputBlacklistByEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
