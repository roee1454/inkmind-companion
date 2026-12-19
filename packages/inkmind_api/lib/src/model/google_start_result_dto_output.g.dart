// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_start_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoogleStartResultDtoOutput _$GoogleStartResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GoogleStartResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['url']);
  final val = GoogleStartResultDtoOutput(
    url: $checkedConvert('url', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$GoogleStartResultDtoOutputToJson(
  GoogleStartResultDtoOutput instance,
) => <String, dynamic>{'url': instance.url};
