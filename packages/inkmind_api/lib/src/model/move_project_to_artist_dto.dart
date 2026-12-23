//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'move_project_to_artist_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MoveProjectToArtistDto {
  /// Returns a new [MoveProjectToArtistDto] instance.
  MoveProjectToArtistDto({

    required  this.staffId,

     this.allowException,

     this.notifyCustomer,

     this.moveAppointments,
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
    
    name: r'moveAppointments',
    required: false,
    includeIfNull: false,
  )


  final bool? moveAppointments;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MoveProjectToArtistDto &&
      other.staffId == staffId &&
      other.allowException == allowException &&
      other.notifyCustomer == notifyCustomer &&
      other.moveAppointments == moveAppointments;

    @override
    int get hashCode =>
        staffId.hashCode +
        allowException.hashCode +
        notifyCustomer.hashCode +
        moveAppointments.hashCode;

  factory MoveProjectToArtistDto.fromJson(Map<String, dynamic> json) => _$MoveProjectToArtistDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MoveProjectToArtistDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

