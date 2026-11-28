//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'password_reset_confirm_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasswordResetConfirmDto {
  /// Returns a new [PasswordResetConfirmDto] instance.
  PasswordResetConfirmDto({

    required  this.token,

    required  this.password,
  });

  @JsonKey(
    
    name: r'token',
    required: true,
    includeIfNull: false,
  )


  final String token;



  @JsonKey(
    
    name: r'password',
    required: true,
    includeIfNull: false,
  )


  final String password;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasswordResetConfirmDto &&
      other.token == token &&
      other.password == password;

    @override
    int get hashCode =>
        token.hashCode +
        password.hashCode;

  factory PasswordResetConfirmDto.fromJson(Map<String, dynamic> json) => _$PasswordResetConfirmDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PasswordResetConfirmDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

