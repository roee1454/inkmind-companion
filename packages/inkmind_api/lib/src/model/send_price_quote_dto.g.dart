// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_price_quote_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendPriceQuoteDto _$SendPriceQuoteDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SendPriceQuoteDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['priceMinIls', 'priceMaxIls', 'depositAmount'],
      );
      final val = SendPriceQuoteDto(
        priceMinIls: $checkedConvert('priceMinIls', (v) => (v as num).toInt()),
        priceMaxIls: $checkedConvert('priceMaxIls', (v) => (v as num).toInt()),
        depositAmount: $checkedConvert(
          'depositAmount',
          (v) => (v as num).toInt(),
        ),
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num?)?.toInt(),
        ),
        date: $checkedConvert('date', (v) => v as String?),
        timeSlot: $checkedConvert('timeSlot', (v) => v as String?),
        estimatedSessions: $checkedConvert(
          'estimatedSessions',
          (v) => (v as num?)?.toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SendPriceQuoteDtoToJson(SendPriceQuoteDto instance) =>
    <String, dynamic>{
      'priceMinIls': instance.priceMinIls,
      'priceMaxIls': instance.priceMaxIls,
      'depositAmount': instance.depositAmount,
      'durationMinutes': ?instance.durationMinutes,
      'date': ?instance.date,
      'timeSlot': ?instance.timeSlot,
      'estimatedSessions': ?instance.estimatedSessions,
    };
