//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'session_dto_output_staff.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionDtoOutputStaff {
  /// Returns a new [SessionDtoOutputStaff] instance.
  SessionDtoOutputStaff({

    required  this.id,

    required  this.name,

    required  this.email,

    required  this.phone,

    required  this.role,

    required  this.isAdmin,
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
    
    name: r'phone',
    required: true,
    includeIfNull: true,
  )


  final String? phone;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: SessionDtoOutputStaffRoleEnum.unknownDefaultOpenApi,
  )


  final SessionDtoOutputStaffRoleEnum role;



  @JsonKey(
    
    name: r'isAdmin',
    required: true,
    includeIfNull: false,
  )


  final bool isAdmin;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionDtoOutputStaff &&
      other.id == id &&
      other.name == name &&
      other.email == email &&
      other.phone == phone &&
      other.role == role &&
      other.isAdmin == isAdmin;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        email.hashCode +
        (phone == null ? 0 : phone.hashCode) +
        role.hashCode +
        isAdmin.hashCode;

  factory SessionDtoOutputStaff.fromJson(Map<String, dynamic> json) => _$SessionDtoOutputStaffFromJson(json);

  Map<String, dynamic> toJson() => _$SessionDtoOutputStaffToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum SessionDtoOutputStaffRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'admin')
admin(r'admin'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const SessionDtoOutputStaffRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


