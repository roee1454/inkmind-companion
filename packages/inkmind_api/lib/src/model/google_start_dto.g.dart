// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_start_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoogleStartDto _$GoogleStartDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GoogleStartDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['codeChallenge']);
      final val = GoogleStartDto(
        codeChallenge: $checkedConvert('codeChallenge', (v) => v as String),
        returnTo: $checkedConvert(
          'returnTo',
          (v) => $enumDecodeNullable(
            _$GoogleStartDtoReturnToEnumEnumMap,
            v,
            unknownValue: GoogleStartDtoReturnToEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$GoogleStartDtoToJson(GoogleStartDto instance) =>
    <String, dynamic>{
      'codeChallenge': instance.codeChallenge,
      'returnTo': ?_$GoogleStartDtoReturnToEnumEnumMap[instance.returnTo],
    };

const _$GoogleStartDtoReturnToEnumEnumMap = {
  GoogleStartDtoReturnToEnum.web: 'web',
  GoogleStartDtoReturnToEnum.app: 'app',
  GoogleStartDtoReturnToEnum.oauth: 'oauth',
  GoogleStartDtoReturnToEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
