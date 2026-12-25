// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'faq_input_dto_location.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FaqInputDtoLocation _$FaqInputDtoLocationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('FaqInputDtoLocation', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['latitude', 'longitude', 'name', 'address'],
      );
      final val = FaqInputDtoLocation(
        latitude: $checkedConvert('latitude', (v) => v as num),
        longitude: $checkedConvert('longitude', (v) => v as num),
        name: $checkedConvert('name', (v) => v as String),
        address: $checkedConvert('address', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$FaqInputDtoLocationToJson(
  FaqInputDtoLocation instance,
) => <String, dynamic>{
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'name': instance.name,
  'address': instance.address,
};
