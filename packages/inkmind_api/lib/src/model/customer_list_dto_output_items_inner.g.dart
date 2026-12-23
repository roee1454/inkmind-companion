// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_list_dto_output_items_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerListDtoOutputItemsInner _$CustomerListDtoOutputItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerListDtoOutputItemsInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'phone',
      'email',
      'source',
      'isVip',
      'chatId',
      'createdAt',
      'updatedAt',
      'lifecycle',
      'healthDeclarationSigned',
      'healthDeclarationDate',
      'healthDeclarationUrl',
      'allergies',
      'medicalNotes',
      'healthDeclarationAnswers',
      'blacklist',
    ],
  );
  final val = CustomerListDtoOutputItemsInner(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String?),
    phone: $checkedConvert('phone', (v) => v as String),
    email: $checkedConvert('email', (v) => v as String?),
    source_: $checkedConvert('source', (v) => v as String?),
    isVip: $checkedConvert('isVip', (v) => v as bool),
    chatId: $checkedConvert('chatId', (v) => v as String?),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
    lifecycle: $checkedConvert(
      'lifecycle',
      (v) => $enumDecode(
        _$CustomerListDtoOutputItemsInnerLifecycleEnumEnumMap,
        v,
        unknownValue:
            CustomerListDtoOutputItemsInnerLifecycleEnum.unknownDefaultOpenApi,
      ),
    ),
    healthDeclarationSigned: $checkedConvert(
      'healthDeclarationSigned',
      (v) => v as bool,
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
      (v) =>
          (v as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as Object)),
    ),
    blacklist: $checkedConvert(
      'blacklist',
      (v) => v == null
          ? null
          : CustomerDtoOutputBlacklist.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$CustomerListDtoOutputItemsInnerToJson(
  CustomerListDtoOutputItemsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'phone': instance.phone,
  'email': instance.email,
  'source': instance.source_,
  'isVip': instance.isVip,
  'chatId': instance.chatId,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'lifecycle':
      _$CustomerListDtoOutputItemsInnerLifecycleEnumEnumMap[instance
          .lifecycle]!,
  'healthDeclarationSigned': instance.healthDeclarationSigned,
  'healthDeclarationDate': instance.healthDeclarationDate?.toIso8601String(),
  'healthDeclarationUrl': instance.healthDeclarationUrl,
  'allergies': instance.allergies,
  'medicalNotes': instance.medicalNotes,
  'healthDeclarationAnswers': instance.healthDeclarationAnswers,
  'blacklist': instance.blacklist?.toJson(),
};

const _$CustomerListDtoOutputItemsInnerLifecycleEnumEnumMap = {
  CustomerListDtoOutputItemsInnerLifecycleEnum.lead: 'lead',
  CustomerListDtoOutputItemsInnerLifecycleEnum.prospect: 'prospect',
  CustomerListDtoOutputItemsInnerLifecycleEnum.client: 'client',
  CustomerListDtoOutputItemsInnerLifecycleEnum.returning: 'returning',
  CustomerListDtoOutputItemsInnerLifecycleEnum.dormant: 'dormant',
  CustomerListDtoOutputItemsInnerLifecycleEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
