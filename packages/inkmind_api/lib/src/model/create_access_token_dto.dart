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





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateAccessTokenDto &&
      other.name == name &&
      other.expiresInDays == expiresInDays;

    @override
    int get hashCode =>
        name.hashCode +
        expiresInDays.hashCode;

  factory CreateAccessTokenDto.fromJson(Map<String, dynamic> json) => _$CreateAccessTokenDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateAccessTokenDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

