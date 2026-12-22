//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'create_access_token_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateAccessTokenDto {
  /// Returns a new [CreateAccessTokenDto] instance.
  CreateAccessTokenDto({

    required  this.name,

     this.expiresInDays,

     this.access,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'expiresInDays',
    required: false,
    includeIfNull: false,
  )


  final int? expiresInDays;



  @JsonKey(
    
    name: r'access',
    required: false,
    includeIfNull: false,
  unknownEnumValue: CreateAccessTokenDtoAccessEnum.unknownDefaultOpenApi,
  )


  final CreateAccessTokenDtoAccessEnum? access;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateAccessTokenDto &&
      other.name == name &&
      other.expiresInDays == expiresInDays &&
      other.access == access;

    @override
    int get hashCode =>
        name.hashCode +
        expiresInDays.hashCode +
        access.hashCode;

  factory CreateAccessTokenDto.fromJson(Map<String, dynamic> json) => _$CreateAccessTokenDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateAccessTokenDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CreateAccessTokenDtoAccessEnum {
@JsonValue(r'read')
read(r'read'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CreateAccessTokenDtoAccessEnum(this.value);

final String value;

@override
String toString() => value;
}


