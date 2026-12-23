//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'move_appointment_to_artist_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MoveAppointmentToArtistDto {
  /// Returns a new [MoveAppointmentToArtistDto] instance.
  MoveAppointmentToArtistDto({

    required  this.staffId,

     this.allowException,

     this.notifyCustomer,

     this.startTime,

     this.moveProject,
  });

  @JsonKey(
    
    name: r'staffId',
    required: true,
    includeIfNull: false,
  )


  final String staffId;



  @JsonKey(
    
    name: r'allowException',
    required: false,
    includeIfNull: false,
  )


  final bool? allowException;



  @JsonKey(
    
    name: r'notifyCustomer',
    required: false,
    includeIfNull: false,
  )


  final bool? notifyCustomer;



  @JsonKey(
    
    name: r'startTime',
    required: false,
    includeIfNull: false,
  )


  final DateTime? startTime;



  @JsonKey(
    
    name: r'moveProject',
    required: false,
    includeIfNull: false,
  )


  final bool? moveProject;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MoveAppointmentToArtistDto &&
      other.staffId == staffId &&
      other.allowException == allowException &&
      other.notifyCustomer == notifyCustomer &&
      other.startTime == startTime &&
      other.moveProject == moveProject;

    @override
    int get hashCode =>
        staffId.hashCode +
        allowException.hashCode +
        notifyCustomer.hashCode +
        startTime.hashCode +
        moveProject.hashCode;

  factory MoveAppointmentToArtistDto.fromJson(Map<String, dynamic> json) => _$MoveAppointmentToArtistDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MoveAppointmentToArtistDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

