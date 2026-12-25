// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'faq_dto_output_location.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FaqDtoOutputLocation _$FaqDtoOutputLocationFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('FaqDtoOutputLocation', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['latitude', 'longitude', 'name', 'address'],
  );
  final val = FaqDtoOutputLocation(
    latitude: $checkedConvert('latitude', (v) => v as num),
    longitude: $checkedConvert('longitude', (v) => v as num),
    name: $checkedConvert('name', (v) => v as String),
    address: $checkedConvert('address', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$FaqDtoOutputLocationToJson(
  FaqDtoOutputLocation instance,
) => <String, dynamic>{
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'name': instance.name,
  'address': instance.address,
};
