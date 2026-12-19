// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_exchange_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoogleExchangeDto _$GoogleExchangeDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GoogleExchangeDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'codeVerifier']);
      final val = GoogleExchangeDto(
        code: $checkedConvert('code', (v) => v as String),
        codeVerifier: $checkedConvert('codeVerifier', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$GoogleExchangeDtoToJson(GoogleExchangeDto instance) =>
    <String, dynamic>{
      'code': instance.code,
      'codeVerifier': instance.codeVerifier,
    };
