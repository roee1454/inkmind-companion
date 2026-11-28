//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'invite_verify_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InviteVerifyDto {
  /// Returns a new [InviteVerifyDto] instance.
  InviteVerifyDto({

    required  this.token,
  });

  @JsonKey(
    
    name: r'token',
    required: true,
    includeIfNull: false,
  )


  final String token;





    @override
    bool operator ==(Object other) => identical(this, other) || other is InviteVerifyDto &&
      other.token == token;

    @override
    int get hashCode =>
        token.hashCode;

  factory InviteVerifyDto.fromJson(Map<String, dynamic> json) => _$InviteVerifyDtoFromJson(json);

  Map<String, dynamic> toJson() => _$InviteVerifyDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

