// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_customer_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateCustomerDto _$CreateCustomerDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateCustomerDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['phone']);
      final val = CreateCustomerDto(
        phone: $checkedConvert('phone', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String?),
        email: $checkedConvert('email', (v) => v as String?),
        source_: $checkedConvert('source', (v) => v as String?),
        isVip: $checkedConvert('isVip', (v) => v as bool?),
        healthDeclarationSigned: $checkedConvert(
          'healthDeclarationSigned',
          (v) => v as bool?,
        ),
        healthDeclarationDate: $checkedConvert(
          'healthDeclarationDate',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        healthDeclarationUrl: $checkedConvert(
          'healthDeclarationUrl',
          (v) => v as String?,
        ),
        allergies: $checkedConvert('allergies', (v) => v as String?),
        medicalNotes: $checkedConvert('medicalNotes', (v) => v as String?),
        healthDeclarationAnswers: $checkedConvert(
          'healthDeclarationAnswers',
          (v) => (v as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as Object),
          ),
        ),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$CreateCustomerDtoToJson(
  CreateCustomerDto instance,
) => <String, dynamic>{
  'phone': instance.phone,
  'name': ?instance.name,
  'email': ?instance.email,
  'source': ?instance.source_,
  'isVip': ?instance.isVip,
  'healthDeclarationSigned': ?instance.healthDeclarationSigned,
  'healthDeclarationDate': ?instance.healthDeclarationDate?.toIso8601String(),
  'healthDeclarationUrl': ?instance.healthDeclarationUrl,
  'allergies': ?instance.allergies,
  'medicalNotes': ?instance.medicalNotes,
  'healthDeclarationAnswers': ?instance.healthDeclarationAnswers,
};
