//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'code_verify_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CodeVerifyDto {
  /// Returns a new [CodeVerifyDto] instance.
  CodeVerifyDto({

    required  this.email,

    required  this.code,
  });

  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CodeVerifyDto &&
      other.email == email &&
      other.code == code;

    @override
    int get hashCode =>
        email.hashCode +
        code.hashCode;

  factory CodeVerifyDto.fromJson(Map<String, dynamic> json) => _$CodeVerifyDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CodeVerifyDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

