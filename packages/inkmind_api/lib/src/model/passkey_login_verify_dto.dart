//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/passkey_login_verify_dto_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'passkey_login_verify_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasskeyLoginVerifyDto {
  /// Returns a new [PasskeyLoginVerifyDto] instance.
  PasskeyLoginVerifyDto({

    required  this.challengeId,

    required  this.response,
  });

  @JsonKey(
    
    name: r'challengeId',
    required: true,
    includeIfNull: false,
  )


  final String challengeId;



  @JsonKey(
    
    name: r'response',
    required: true,
    includeIfNull: false,
  )


  final PasskeyLoginVerifyDtoResponse response;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasskeyLoginVerifyDto &&
      other.challengeId == challengeId &&
      other.response == response;

    @override
    int get hashCode =>
        challengeId.hashCode +
        response.hashCode;

  factory PasskeyLoginVerifyDto.fromJson(Map<String, dynamic> json) => _$PasskeyLoginVerifyDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PasskeyLoginVerifyDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

