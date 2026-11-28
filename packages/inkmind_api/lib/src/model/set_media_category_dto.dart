//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'set_media_category_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SetMediaCategoryDto {
  /// Returns a new [SetMediaCategoryDto] instance.
  SetMediaCategoryDto({

    required  this.category,
  });

  @JsonKey(
    
    name: r'category',
    required: true,
    includeIfNull: true,
  unknownEnumValue: SetMediaCategoryDtoCategoryEnum.unknownDefaultOpenApi,
  )


  final SetMediaCategoryDtoCategoryEnum? category;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SetMediaCategoryDto &&
      other.category == category;

    @override
    int get hashCode =>
        (category == null ? 0 : category.hashCode);

  factory SetMediaCategoryDto.fromJson(Map<String, dynamic> json) => _$SetMediaCategoryDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SetMediaCategoryDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum SetMediaCategoryDtoCategoryEnum {
@JsonValue(r'inspiration')
inspiration(r'inspiration'),
@JsonValue(r'verification')
verification(r'verification'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const SetMediaCategoryDtoCategoryEnum(this.value);

final String value;

@override
String toString() => value;
}


