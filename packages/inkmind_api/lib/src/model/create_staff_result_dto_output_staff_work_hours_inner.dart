//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'create_staff_result_dto_output_staff_work_hours_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateStaffResultDtoOutputStaffWorkHoursInner {
  /// Returns a new [CreateStaffResultDtoOutputStaffWorkHoursInner] instance.
  CreateStaffResultDtoOutputStaffWorkHoursInner({

    required  this.dayOfWeek,

    required  this.startTime,

    required  this.endTime,
  });

          // minimum: 0
          // maximum: 6
  @JsonKey(
    
    name: r'dayOfWeek',
    required: true,
    includeIfNull: false,
  )


  final int dayOfWeek;



  @JsonKey(
    
    name: r'startTime',
    required: true,
    includeIfNull: false,
  )


  final String startTime;



  @JsonKey(
    
    name: r'endTime',
    required: true,
    includeIfNull: false,
  )


  final String endTime;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateStaffResultDtoOutputStaffWorkHoursInner &&
      other.dayOfWeek == dayOfWeek &&
      other.startTime == startTime &&
      other.endTime == endTime;

    @override
    int get hashCode =>
        dayOfWeek.hashCode +
        startTime.hashCode +
        endTime.hashCode;

  factory CreateStaffResultDtoOutputStaffWorkHoursInner.fromJson(Map<String, dynamic> json) => _$CreateStaffResultDtoOutputStaffWorkHoursInnerFromJson(json);

  Map<String, dynamic> toJson() => _$CreateStaffResultDtoOutputStaffWorkHoursInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

