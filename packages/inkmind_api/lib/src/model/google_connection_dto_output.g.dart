// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_connection_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoogleConnectionDtoOutput _$GoogleConnectionDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GoogleConnectionDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'staffId',
      'staffName',
      'email',
      'picture',
      'connectedAt',
    ],
  );
  final val = GoogleConnectionDtoOutput(
    staffId: $checkedConvert('staffId', (v) => v as String),
    staffName: $checkedConvert('staffName', (v) => v as String?),
    email: $checkedConvert('email', (v) => v as String?),
    picture: $checkedConvert('picture', (v) => v as String?),
    connectedAt: $checkedConvert(
      'connectedAt',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$GoogleConnectionDtoOutputToJson(
  GoogleConnectionDtoOutput instance,
) => <String, dynamic>{
  'staffId': instance.staffId,
  'staffName': instance.staffName,
  'email': instance.email,
  'picture': instance.picture,
  'connectedAt': instance.connectedAt.toIso8601String(),
};
