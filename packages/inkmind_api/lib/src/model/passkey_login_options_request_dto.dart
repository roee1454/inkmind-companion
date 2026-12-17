//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'passkey_login_options_request_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasskeyLoginOptionsRequestDto {
  /// Returns a new [PasskeyLoginOptionsRequestDto] instance.
  PasskeyLoginOptionsRequestDto({

     this.credentialId,
  });

  @JsonKey(
    
    name: r'credentialId',
    required: false,
    includeIfNull: false,
  )


  final String? credentialId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasskeyLoginOptionsRequestDto &&
      other.credentialId == credentialId;

    @override
    int get hashCode =>
        credentialId.hashCode;

  factory PasskeyLoginOptionsRequestDto.fromJson(Map<String, dynamic> json) => _$PasskeyLoginOptionsRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PasskeyLoginOptionsRequestDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

