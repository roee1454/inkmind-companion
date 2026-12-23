// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_studio_settings_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateStudioSettingsDto _$UpdateStudioSettingsDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateStudioSettingsDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['studioName']);
  final val = UpdateStudioSettingsDto(
    studioName: $checkedConvert('studioName', (v) => v as String),
    address: $checkedConvert('address', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$UpdateStudioSettingsDtoToJson(
  UpdateStudioSettingsDto instance,
) => <String, dynamic>{
  'studioName': instance.studioName,
  'address': ?instance.address,
};
