// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_details_dto_output_customer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectDetailsDtoOutputCustomer _$ProjectDetailsDtoOutputCustomerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectDetailsDtoOutputCustomer', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'name', 'phone']);
  final val = ProjectDetailsDtoOutputCustomer(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String?),
    phone: $checkedConvert('phone', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ProjectDetailsDtoOutputCustomerToJson(
  ProjectDetailsDtoOutputCustomer instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'phone': instance.phone,
};
