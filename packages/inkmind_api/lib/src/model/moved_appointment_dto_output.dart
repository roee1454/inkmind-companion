//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'moved_appointment_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MovedAppointmentDtoOutput {
  /// Returns a new [MovedAppointmentDtoOutput] instance.
  MovedAppointmentDtoOutput({

    required  this.projectId,
  });

  @JsonKey(
    
    name: r'projectId',
    required: true,
    includeIfNull: false,
  )


  final String projectId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MovedAppointmentDtoOutput &&
      other.projectId == projectId;

    @override
    int get hashCode =>
        projectId.hashCode;

  factory MovedAppointmentDtoOutput.fromJson(Map<String, dynamic> json) => _$MovedAppointmentDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$MovedAppointmentDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

