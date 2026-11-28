//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'invite_verify_result_dto_output_staff.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InviteVerifyResultDtoOutputStaff {
  /// Returns a new [InviteVerifyResultDtoOutputStaff] instance.
  InviteVerifyResultDtoOutputStaff({

    required  this.id,

    required  this.name,

    required  this.email,

    required  this.role,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: InviteVerifyResultDtoOutputStaffRoleEnum.unknownDefaultOpenApi,
  )


  final InviteVerifyResultDtoOutputStaffRoleEnum role;





    @override
    bool operator ==(Object other) => identical(this, other) || other is InviteVerifyResultDtoOutputStaff &&
      other.id == id &&
      other.name == name &&
      other.email == email &&
      other.role == role;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        email.hashCode +
        role.hashCode;

  factory InviteVerifyResultDtoOutputStaff.fromJson(Map<String, dynamic> json) => _$InviteVerifyResultDtoOutputStaffFromJson(json);

  Map<String, dynamic> toJson() => _$InviteVerifyResultDtoOutputStaffToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum InviteVerifyResultDtoOutputStaffRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'admin')
admin(r'admin'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const InviteVerifyResultDtoOutputStaffRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


