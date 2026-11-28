//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/appointment_dto_output_project_position.dart';
import 'package:json_annotation/json_annotation.dart';

part 'project_details_dto_output_timeline_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectDetailsDtoOutputTimelineInner {
  /// Returns a new [ProjectDetailsDtoOutputTimelineInner] instance.
  ProjectDetailsDtoOutputTimelineInner({

    required  this.id,

    required  this.kind,

    required  this.status,

    required  this.startTime,

    required  this.projectPosition,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectDetailsDtoOutputTimelineInnerKindEnum.unknownDefaultOpenApi,
  )


  final ProjectDetailsDtoOutputTimelineInnerKindEnum kind;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectDetailsDtoOutputTimelineInnerStatusEnum.unknownDefaultOpenApi,
  )


  final ProjectDetailsDtoOutputTimelineInnerStatusEnum status;



  @JsonKey(
    
    name: r'startTime',
    required: true,
    includeIfNull: false,
  )


  final DateTime startTime;



  @JsonKey(
    
    name: r'projectPosition',
    required: true,
    includeIfNull: true,
  )


  final AppointmentDtoOutputProjectPosition? projectPosition;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectDetailsDtoOutputTimelineInner &&
      other.id == id &&
      other.kind == kind &&
      other.status == status &&
      other.startTime == startTime &&
      other.projectPosition == projectPosition;

    @override
    int get hashCode =>
        id.hashCode +
        kind.hashCode +
        status.hashCode +
        startTime.hashCode +
        (projectPosition == null ? 0 : projectPosition.hashCode);

  factory ProjectDetailsDtoOutputTimelineInner.fromJson(Map<String, dynamic> json) => _$ProjectDetailsDtoOutputTimelineInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectDetailsDtoOutputTimelineInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ProjectDetailsDtoOutputTimelineInnerKindEnum {
@JsonValue(r'consultation')
consultation(r'consultation'),
@JsonValue(r'session')
session(r'session'),
@JsonValue(r'touch_up')
touchUp(r'touch_up'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectDetailsDtoOutputTimelineInnerKindEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ProjectDetailsDtoOutputTimelineInnerStatusEnum {
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'confirmed')
confirmed(r'confirmed'),
@JsonValue(r'cancelled')
cancelled(r'cancelled'),
@JsonValue(r'completed')
completed(r'completed'),
@JsonValue(r'no_show')
noShow(r'no_show'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectDetailsDtoOutputTimelineInnerStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


