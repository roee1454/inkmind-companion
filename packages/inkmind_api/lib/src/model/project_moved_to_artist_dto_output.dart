//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/project_moved_to_artist_dto_output_project.dart';
import 'package:json_annotation/json_annotation.dart';

part 'project_moved_to_artist_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectMovedToArtistDtoOutput {
  /// Returns a new [ProjectMovedToArtistDtoOutput] instance.
  ProjectMovedToArtistDtoOutput({

    required  this.project,

    required  this.movedAppointmentIds,

    required  this.customerTold,
  });

  @JsonKey(
    
    name: r'project',
    required: true,
    includeIfNull: false,
  )


  final ProjectMovedToArtistDtoOutputProject project;



  @JsonKey(
    
    name: r'movedAppointmentIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> movedAppointmentIds;



  @JsonKey(
    
    name: r'customerTold',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectMovedToArtistDtoOutputCustomerToldEnum.unknownDefaultOpenApi,
  )


  final ProjectMovedToArtistDtoOutputCustomerToldEnum customerTold;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectMovedToArtistDtoOutput &&
      other.project == project &&
      other.movedAppointmentIds == movedAppointmentIds &&
      other.customerTold == customerTold;

    @override
    int get hashCode =>
        project.hashCode +
        movedAppointmentIds.hashCode +
        customerTold.hashCode;

  factory ProjectMovedToArtistDtoOutput.fromJson(Map<String, dynamic> json) => _$ProjectMovedToArtistDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectMovedToArtistDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ProjectMovedToArtistDtoOutputCustomerToldEnum {
@JsonValue(r'sent')
sent(r'sent'),
@JsonValue(r'not_asked')
notAsked(r'not_asked'),
@JsonValue(r'window_closed')
windowClosed(r'window_closed'),
@JsonValue(r'no_conversation')
noConversation(r'no_conversation'),
@JsonValue(r'blocked')
blocked(r'blocked'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectMovedToArtistDtoOutputCustomerToldEnum(this.value);

final String value;

@override
String toString() => value;
}


