//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/update_staff_dto_work_hours_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_staff_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateStaffDto {
  /// Returns a new [UpdateStaffDto] instance.
  UpdateStaffDto({

     this.name,

     this.email,

     this.phone,

     this.role,

     this.active,

     this.portfolioUrl,

     this.bio,

     this.workHours,
  });

  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;



  @JsonKey(
    
    name: r'email',
    required: false,
    includeIfNull: false,
  )


  final String? email;



  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final String? phone;



  @JsonKey(
    
    name: r'role',
    required: false,
    includeIfNull: false,
  unknownEnumValue: UpdateStaffDtoRoleEnum.unknownDefaultOpenApi,
  )


  final UpdateStaffDtoRoleEnum? role;



  @JsonKey(
    
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;



  @JsonKey(
    
    name: r'portfolioUrl',
    required: false,
    includeIfNull: false,
  )


  final String? portfolioUrl;



  @JsonKey(
    
    name: r'bio',
    required: false,
    includeIfNull: false,
  )


  final String? bio;



  @JsonKey(
    
    name: r'workHours',
    required: false,
    includeIfNull: false,
  )


  final List<UpdateStaffDtoWorkHoursInner>? workHours;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateStaffDto &&
      other.name == name &&
      other.email == email &&
      other.phone == phone &&
      other.role == role &&
      other.active == active &&
      other.portfolioUrl == portfolioUrl &&
      other.bio == bio &&
      other.workHours == workHours;

    @override
    int get hashCode =>
        name.hashCode +
        email.hashCode +
        phone.hashCode +
        role.hashCode +
        active.hashCode +
        portfolioUrl.hashCode +
        (bio == null ? 0 : bio.hashCode) +
        workHours.hashCode;

  factory UpdateStaffDto.fromJson(Map<String, dynamic> json) => _$UpdateStaffDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateStaffDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum UpdateStaffDtoRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'admin')
admin(r'admin'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const UpdateStaffDtoRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


