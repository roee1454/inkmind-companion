//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'project_details_dto_output_other_projects_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectDetailsDtoOutputOtherProjectsInner {
  /// Returns a new [ProjectDetailsDtoOutputOtherProjectsInner] instance.
  ProjectDetailsDtoOutputOtherProjectsInner({

    required  this.id,

    required  this.title,

    required  this.stage,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'stage',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectDetailsDtoOutputOtherProjectsInnerStageEnum.unknownDefaultOpenApi,
  )


  final ProjectDetailsDtoOutputOtherProjectsInnerStageEnum stage;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectDetailsDtoOutputOtherProjectsInner &&
      other.id == id &&
      other.title == title &&
      other.stage == stage;

    @override
    int get hashCode =>
        id.hashCode +
        title.hashCode +
        stage.hashCode;

  factory ProjectDetailsDtoOutputOtherProjectsInner.fromJson(Map<String, dynamic> json) => _$ProjectDetailsDtoOutputOtherProjectsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectDetailsDtoOutputOtherProjectsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ProjectDetailsDtoOutputOtherProjectsInnerStageEnum {
@JsonValue(r'inquiry')
inquiry(r'inquiry'),
@JsonValue(r'consultation_scheduled')
consultationScheduled(r'consultation_scheduled'),
@JsonValue(r'consultation_done')
consultationDone(r'consultation_done'),
@JsonValue(r'quoted')
quoted(r'quoted'),
@JsonValue(r'booked')
booked(r'booked'),
@JsonValue(r'in_progress')
inProgress(r'in_progress'),
@JsonValue(r'completed')
completed(r'completed'),
@JsonValue(r'lost')
lost(r'lost'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectDetailsDtoOutputOtherProjectsInnerStageEnum(this.value);

final String value;

@override
String toString() => value;
}


