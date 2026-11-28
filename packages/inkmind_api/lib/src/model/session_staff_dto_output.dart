//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'session_staff_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionStaffDtoOutput {
  /// Returns a new [SessionStaffDtoOutput] instance.
  SessionStaffDtoOutput({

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
  unknownEnumValue: SessionStaffDtoOutputRoleEnum.unknownDefaultOpenApi,
  )


  final SessionStaffDtoOutputRoleEnum role;



  @JsonKey(
    
    name: r'isAdmin',
    required: true,
    includeIfNull: false,
  )


  final bool isAdmin;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionStaffDtoOutput &&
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

  factory SessionStaffDtoOutput.fromJson(Map<String, dynamic> json) => _$SessionStaffDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$SessionStaffDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum SessionStaffDtoOutputRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'admin')
admin(r'admin'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const SessionStaffDtoOutputRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


