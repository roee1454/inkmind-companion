// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pause_bot_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PauseBotDto _$PauseBotDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PauseBotDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['until']);
      final val = PauseBotDto(
        until: $checkedConvert('until', (v) => DateTime.parse(v as String)),
      );
      return val;
    });

Map<String, dynamic> _$PauseBotDtoToJson(PauseBotDto instance) =>
    <String, dynamic>{'until': instance.until.toIso8601String()};
