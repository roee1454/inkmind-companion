// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_media_category_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SetMediaCategoryDto _$SetMediaCategoryDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SetMediaCategoryDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['category']);
      final val = SetMediaCategoryDto(
        category: $checkedConvert(
          'category',
          (v) => $enumDecodeNullable(
            _$SetMediaCategoryDtoCategoryEnumEnumMap,
            v,
            unknownValue: SetMediaCategoryDtoCategoryEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SetMediaCategoryDtoToJson(
  SetMediaCategoryDto instance,
) => <String, dynamic>{
  'category': _$SetMediaCategoryDtoCategoryEnumEnumMap[instance.category],
};

const _$SetMediaCategoryDtoCategoryEnumEnumMap = {
  SetMediaCategoryDtoCategoryEnum.inspiration: 'inspiration',
  SetMediaCategoryDtoCategoryEnum.verification: 'verification',
  SetMediaCategoryDtoCategoryEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
