// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_cards_dto_output_cards_inner_customer_blacklist.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardsDtoOutputCardsInnerCustomerBlacklist
_$BotCardsDtoOutputCardsInnerCustomerBlacklistFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardsDtoOutputCardsInnerCustomerBlacklist', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['reason', 'note']);
  final val = BotCardsDtoOutputCardsInnerCustomerBlacklist(
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecode(
        _$BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnumEnumMap,
        v,
        unknownValue: BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnum
            .unknownDefaultOpenApi,
      ),
    ),
    note: $checkedConvert('note', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$BotCardsDtoOutputCardsInnerCustomerBlacklistToJson(
  BotCardsDtoOutputCardsInnerCustomerBlacklist instance,
) => <String, dynamic>{
  'reason':
      _$BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnumEnumMap[instance
          .reason]!,
  'note': instance.note,
};

const _$BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnumEnumMap = {
  BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnum.noShow: 'no_show',
  BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnum.abusive: 'abusive',
  BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnum.unpleasant:
      'unpleasant',
  BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnum.other: 'other',
  BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
