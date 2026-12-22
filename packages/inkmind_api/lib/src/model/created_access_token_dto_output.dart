//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'created_access_token_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreatedAccessTokenDtoOutput {
  /// Returns a new [CreatedAccessTokenDtoOutput] instance.
  CreatedAccessTokenDtoOutput({

    required  this.id,

    required  this.name,

    required  this.prefix,

    required  this.access,

    required  this.expiresAt,

    required  this.lastUsedAt,

    required  this.revokedAt,

    required  this.createdAt,

    required  this.token,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'prefix',
    required: true,
    includeIfNull: false,
  )


  final String prefix;



  @JsonKey(
    
    name: r'access',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CreatedAccessTokenDtoOutputAccessEnum.unknownDefaultOpenApi,
  )


  final CreatedAccessTokenDtoOutputAccessEnum access;



  @JsonKey(
    
    name: r'expiresAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? expiresAt;



  @JsonKey(
    
    name: r'lastUsedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? lastUsedAt;



  @JsonKey(
    
    name: r'revokedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? revokedAt;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'token',
    required: true,
    includeIfNull: false,
  )


  final String token;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreatedAccessTokenDtoOutput &&
      other.id == id &&
      other.name == name &&
      other.prefix == prefix &&
      other.access == access &&
      other.expiresAt == expiresAt &&
      other.lastUsedAt == lastUsedAt &&
      other.revokedAt == revokedAt &&
      other.createdAt == createdAt &&
      other.token == token;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        prefix.hashCode +
        access.hashCode +
        (expiresAt == null ? 0 : expiresAt.hashCode) +
        (lastUsedAt == null ? 0 : lastUsedAt.hashCode) +
        (revokedAt == null ? 0 : revokedAt.hashCode) +
        createdAt.hashCode +
        token.hashCode;

  factory CreatedAccessTokenDtoOutput.fromJson(Map<String, dynamic> json) => _$CreatedAccessTokenDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$CreatedAccessTokenDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CreatedAccessTokenDtoOutputAccessEnum {
@JsonValue(r'read')
read(r'read'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CreatedAccessTokenDtoOutputAccessEnum(this.value);

final String value;

@override
String toString() => value;
}


