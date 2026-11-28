//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'code_request_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CodeRequestDto {
  /// Returns a new [CodeRequestDto] instance.
  CodeRequestDto({

    required  this.email,
  });

  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CodeRequestDto &&
      other.email == email;

    @override
    int get hashCode =>
        email.hashCode;

  factory CodeRequestDto.fromJson(Map<String, dynamic> json) => _$CodeRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CodeRequestDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

