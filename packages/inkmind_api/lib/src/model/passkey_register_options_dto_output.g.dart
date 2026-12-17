// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passkey_register_options_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasskeyRegisterOptionsDtoOutput _$PasskeyRegisterOptionsDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PasskeyRegisterOptionsDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['options']);
  final val = PasskeyRegisterOptionsDtoOutput(
    options: $checkedConvert(
      'options',
      (v) =>
          (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
    ),
  );
  return val;
});

Map<String, dynamic> _$PasskeyRegisterOptionsDtoOutputToJson(
  PasskeyRegisterOptionsDtoOutput instance,
) => <String, dynamic>{'options': instance.options};
