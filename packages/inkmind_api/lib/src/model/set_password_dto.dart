//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'set_password_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SetPasswordDto {
  /// Returns a new [SetPasswordDto] instance.
  SetPasswordDto({

    required  this.password,
  });

  @JsonKey(
    
    name: r'password',
    required: true,
    includeIfNull: false,
  )


  final String password;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SetPasswordDto &&
      other.password == password;

    @override
    int get hashCode =>
        password.hashCode;

  factory SetPasswordDto.fromJson(Map<String, dynamic> json) => _$SetPasswordDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SetPasswordDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

