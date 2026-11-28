//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'password_reset_request_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasswordResetRequestDto {
  /// Returns a new [PasswordResetRequestDto] instance.
  PasswordResetRequestDto({

    required  this.email,
  });

  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasswordResetRequestDto &&
      other.email == email;

    @override
    int get hashCode =>
        email.hashCode;

  factory PasswordResetRequestDto.fromJson(Map<String, dynamic> json) => _$PasswordResetRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PasswordResetRequestDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

