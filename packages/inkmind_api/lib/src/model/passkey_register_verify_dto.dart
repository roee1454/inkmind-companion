//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/passkey_login_verify_dto_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'passkey_register_verify_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasskeyRegisterVerifyDto {
  /// Returns a new [PasskeyRegisterVerifyDto] instance.
  PasskeyRegisterVerifyDto({

    required  this.response,

    required  this.deviceName,
  });

  @JsonKey(
    
    name: r'response',
    required: true,
    includeIfNull: false,
  )


  final PasskeyLoginVerifyDtoResponse response;



  @JsonKey(
    
    name: r'deviceName',
    required: true,
    includeIfNull: false,
  )


  final String deviceName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasskeyRegisterVerifyDto &&
      other.response == response &&
      other.deviceName == deviceName;

    @override
    int get hashCode =>
        response.hashCode +
        deviceName.hashCode;

  factory PasskeyRegisterVerifyDto.fromJson(Map<String, dynamic> json) => _$PasskeyRegisterVerifyDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PasskeyRegisterVerifyDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

