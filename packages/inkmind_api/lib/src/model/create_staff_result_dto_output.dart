//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/create_staff_result_dto_output_staff.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_staff_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateStaffResultDtoOutput {
  /// Returns a new [CreateStaffResultDtoOutput] instance.
  CreateStaffResultDtoOutput({

    required  this.inviteUrl,

    required  this.emailSent,

    required  this.staff,
  });

  @JsonKey(
    
    name: r'inviteUrl',
    required: true,
    includeIfNull: false,
  )


  final String inviteUrl;



  @JsonKey(
    
    name: r'emailSent',
    required: true,
    includeIfNull: false,
  )


  final bool emailSent;



  @JsonKey(
    
    name: r'staff',
    required: true,
    includeIfNull: false,
  )


  final CreateStaffResultDtoOutputStaff staff;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateStaffResultDtoOutput &&
      other.inviteUrl == inviteUrl &&
      other.emailSent == emailSent &&
      other.staff == staff;

    @override
    int get hashCode =>
        inviteUrl.hashCode +
        emailSent.hashCode +
        staff.hashCode;

  factory CreateStaffResultDtoOutput.fromJson(Map<String, dynamic> json) => _$CreateStaffResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$CreateStaffResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

