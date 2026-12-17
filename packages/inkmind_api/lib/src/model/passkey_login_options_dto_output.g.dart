// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passkey_login_options_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasskeyLoginOptionsDtoOutput _$PasskeyLoginOptionsDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PasskeyLoginOptionsDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['challengeId', 'options']);
  final val = PasskeyLoginOptionsDtoOutput(
    challengeId: $checkedConvert('challengeId', (v) => v as String),
    options: $checkedConvert(
      'options',
      (v) =>
          (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
    ),
  );
  return val;
});

Map<String, dynamic> _$PasskeyLoginOptionsDtoOutputToJson(
  PasskeyLoginOptionsDtoOutput instance,
) => <String, dynamic>{
  'challengeId': instance.challengeId,
  'options': instance.options,
};
