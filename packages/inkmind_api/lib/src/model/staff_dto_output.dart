//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/create_staff_result_dto_output_staff_work_hours_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'staff_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StaffDtoOutput {
  /// Returns a new [StaffDtoOutput] instance.
  StaffDtoOutput({

    required  this.id,

    required  this.name,

    required  this.email,

    required  this.phone,

    required  this.role,

    required  this.active,

    required  this.portfolioUrl,

    required  this.bio,

    required  this.avatarUrl,

    required  this.workHours,

    required  this.invitePending,

    required  this.inviteExpiresAt,

    required  this.googleLinked,

    required  this.notificationsEnabled,

    required  this.notificationLevel,

    required  this.createdAt,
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
  unknownEnumValue: StaffDtoOutputRoleEnum.unknownDefaultOpenApi,
  )


  final StaffDtoOutputRoleEnum role;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;



  @JsonKey(
    
    name: r'portfolioUrl',
    required: true,
    includeIfNull: true,
  )


  final String? portfolioUrl;



  @JsonKey(
    
    name: r'bio',
    required: true,
    includeIfNull: true,
  )


  final String? bio;



  @JsonKey(
    
    name: r'avatarUrl',
    required: true,
    includeIfNull: true,
  )


  final String? avatarUrl;



  @JsonKey(
    
    name: r'workHours',
    required: true,
    includeIfNull: false,
  )


  final List<CreateStaffResultDtoOutputStaffWorkHoursInner> workHours;



  @JsonKey(
    
    name: r'invitePending',
    required: true,
    includeIfNull: false,
  )


  final bool invitePending;



  @JsonKey(
    
    name: r'inviteExpiresAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? inviteExpiresAt;



  @JsonKey(
    
    name: r'googleLinked',
    required: true,
    includeIfNull: false,
  )


  final bool googleLinked;



  @JsonKey(
    
    name: r'notificationsEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool notificationsEnabled;



  @JsonKey(
    
    name: r'notificationLevel',
    required: true,
    includeIfNull: false,
  unknownEnumValue: StaffDtoOutputNotificationLevelEnum.unknownDefaultOpenApi,
  )


  final StaffDtoOutputNotificationLevelEnum notificationLevel;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StaffDtoOutput &&
      other.id == id &&
      other.name == name &&
      other.email == email &&
      other.phone == phone &&
      other.role == role &&
      other.active == active &&
      other.portfolioUrl == portfolioUrl &&
      other.bio == bio &&
      other.avatarUrl == avatarUrl &&
      other.workHours == workHours &&
      other.invitePending == invitePending &&
      other.inviteExpiresAt == inviteExpiresAt &&
      other.googleLinked == googleLinked &&
      other.notificationsEnabled == notificationsEnabled &&
      other.notificationLevel == notificationLevel &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        email.hashCode +
        (phone == null ? 0 : phone.hashCode) +
        role.hashCode +
        active.hashCode +
        (portfolioUrl == null ? 0 : portfolioUrl.hashCode) +
        (bio == null ? 0 : bio.hashCode) +
        (avatarUrl == null ? 0 : avatarUrl.hashCode) +
        workHours.hashCode +
        invitePending.hashCode +
        (inviteExpiresAt == null ? 0 : inviteExpiresAt.hashCode) +
        googleLinked.hashCode +
        notificationsEnabled.hashCode +
        notificationLevel.hashCode +
        createdAt.hashCode;

  factory StaffDtoOutput.fromJson(Map<String, dynamic> json) => _$StaffDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$StaffDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum StaffDtoOutputRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'admin')
admin(r'admin'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const StaffDtoOutputRoleEnum(this.value);

final String value;

@override
String toString() => value;
}



enum StaffDtoOutputNotificationLevelEnum {
@JsonValue(r'mine')
mine(r'mine'),
@JsonValue(r'system')
system(r'system'),
@JsonValue(r'everything')
everything(r'everything'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const StaffDtoOutputNotificationLevelEnum(this.value);

final String value;

@override
String toString() => value;
}


