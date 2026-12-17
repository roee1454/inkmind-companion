//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'passkey_login_verify_dto_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasskeyLoginVerifyDtoResponse {
  /// Returns a new [PasskeyLoginVerifyDtoResponse] instance.
  PasskeyLoginVerifyDtoResponse({

    required  this.id,

    required  this.rawId,

    required  this.type,

    required  this.response,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'rawId',
    required: true,
    includeIfNull: false,
  )


  final String rawId;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  unknownEnumValue: PasskeyLoginVerifyDtoResponseTypeEnum.unknownDefaultOpenApi,
  )


  final PasskeyLoginVerifyDtoResponseTypeEnum type;



  @JsonKey(
    
    name: r'response',
    required: true,
    includeIfNull: false,
  )


  final Map<String, Object> response;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasskeyLoginVerifyDtoResponse &&
      other.id == id &&
      other.rawId == rawId &&
      other.type == type &&
      other.response == response;

    @override
    int get hashCode =>
        id.hashCode +
        rawId.hashCode +
        type.hashCode +
        response.hashCode;

  factory PasskeyLoginVerifyDtoResponse.fromJson(Map<String, dynamic> json) => _$PasskeyLoginVerifyDtoResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PasskeyLoginVerifyDtoResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum PasskeyLoginVerifyDtoResponseTypeEnum {
@JsonValue(r'public-key')
publicKey(r'public-key'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const PasskeyLoginVerifyDtoResponseTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


