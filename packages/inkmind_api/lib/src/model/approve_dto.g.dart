// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approve_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApproveDto _$ApproveDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'ApproveDto',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'client_id',
        'redirect_uri',
        'code_challenge',
        'code_challenge_method',
      ],
    );
    final val = ApproveDto(
      clientId: $checkedConvert('client_id', (v) => v as String),
      redirectUri: $checkedConvert('redirect_uri', (v) => v as String),
      codeChallenge: $checkedConvert('code_challenge', (v) => v as String),
      codeChallengeMethod: $checkedConvert(
        'code_challenge_method',
        (v) => $enumDecode(
          _$ApproveDtoCodeChallengeMethodEnumEnumMap,
          v,
          unknownValue: ApproveDtoCodeChallengeMethodEnum.unknownDefaultOpenApi,
        ),
      ),
      state: $checkedConvert('state', (v) => v as String?),
      access: $checkedConvert(
        'access',
        (v) => $enumDecodeNullable(
          _$ApproveDtoAccessEnumEnumMap,
          v,
          unknownValue: ApproveDtoAccessEnum.unknownDefaultOpenApi,
        ),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'clientId': 'client_id',
    'redirectUri': 'redirect_uri',
    'codeChallenge': 'code_challenge',
    'codeChallengeMethod': 'code_challenge_method',
  },
);

Map<String, dynamic> _$ApproveDtoToJson(
  ApproveDto instance,
) => <String, dynamic>{
  'client_id': instance.clientId,
  'redirect_uri': instance.redirectUri,
  'code_challenge': instance.codeChallenge,
  'code_challenge_method':
      _$ApproveDtoCodeChallengeMethodEnumEnumMap[instance.codeChallengeMethod]!,
  'state': ?instance.state,
  'access': ?_$ApproveDtoAccessEnumEnumMap[instance.access],
};

const _$ApproveDtoCodeChallengeMethodEnumEnumMap = {
  ApproveDtoCodeChallengeMethodEnum.s256: 'S256',
  ApproveDtoCodeChallengeMethodEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ApproveDtoAccessEnumEnumMap = {
  ApproveDtoAccessEnum.read: 'read',
  ApproveDtoAccessEnum.staff: 'staff',
  ApproveDtoAccessEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
