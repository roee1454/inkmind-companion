// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_target_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteTargetDto _$DeleteTargetDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeleteTargetDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['collection', 'id']);
      final val = DeleteTargetDto(
        collection: $checkedConvert(
          'collection',
          (v) => $enumDecode(
            _$DeleteTargetDtoCollectionEnumEnumMap,
            v,
            unknownValue: DeleteTargetDtoCollectionEnum.unknownDefaultOpenApi,
          ),
        ),
        id: $checkedConvert('id', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$DeleteTargetDtoToJson(
  DeleteTargetDto instance,
) => <String, dynamic>{
  'collection': _$DeleteTargetDtoCollectionEnumEnumMap[instance.collection]!,
  'id': instance.id,
};

const _$DeleteTargetDtoCollectionEnumEnumMap = {
  DeleteTargetDtoCollectionEnum.customers: 'customers',
  DeleteTargetDtoCollectionEnum.appointments: 'appointments',
  DeleteTargetDtoCollectionEnum.conversations: 'conversations',
  DeleteTargetDtoCollectionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
