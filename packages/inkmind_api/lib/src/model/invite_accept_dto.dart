//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'invite_accept_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InviteAcceptDto {
  /// Returns a new [InviteAcceptDto] instance.
  InviteAcceptDto({

    required  this.token,

    required  this.password,

    required  this.phone,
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



  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;





    @override
    bool operator ==(Object other) => identical(this, other) || other is InviteAcceptDto &&
      other.token == token &&
      other.password == password &&
      other.phone == phone;

    @override
    int get hashCode =>
        token.hashCode +
        password.hashCode +
        phone.hashCode;

  factory InviteAcceptDto.fromJson(Map<String, dynamic> json) => _$InviteAcceptDtoFromJson(json);

  Map<String, dynamic> toJson() => _$InviteAcceptDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

