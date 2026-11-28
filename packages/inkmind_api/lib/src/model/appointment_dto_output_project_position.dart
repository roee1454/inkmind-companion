//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'appointment_dto_output_project_position.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentDtoOutputProjectPosition {
  /// Returns a new [AppointmentDtoOutputProjectPosition] instance.
  AppointmentDtoOutputProjectPosition({

    required  this.sessionNumber,

    required  this.sessionCount,

    required  this.hasConsultation,

    required  this.appointmentCount,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'sessionNumber',
    required: true,
    includeIfNull: true,
  )


  final int? sessionNumber;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'sessionCount',
    required: true,
    includeIfNull: false,
  )


  final int sessionCount;



  @JsonKey(
    
    name: r'hasConsultation',
    required: true,
    includeIfNull: false,
  )


  final bool hasConsultation;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'appointmentCount',
    required: true,
    includeIfNull: false,
  )


  final int appointmentCount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentDtoOutputProjectPosition &&
      other.sessionNumber == sessionNumber &&
      other.sessionCount == sessionCount &&
      other.hasConsultation == hasConsultation &&
      other.appointmentCount == appointmentCount;

    @override
    int get hashCode =>
        (sessionNumber == null ? 0 : sessionNumber.hashCode) +
        sessionCount.hashCode +
        hasConsultation.hashCode +
        appointmentCount.hashCode;

  factory AppointmentDtoOutputProjectPosition.fromJson(Map<String, dynamic> json) => _$AppointmentDtoOutputProjectPositionFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentDtoOutputProjectPositionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

