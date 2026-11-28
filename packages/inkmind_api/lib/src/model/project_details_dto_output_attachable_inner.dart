//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'project_details_dto_output_attachable_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectDetailsDtoOutputAttachableInner {
  /// Returns a new [ProjectDetailsDtoOutputAttachableInner] instance.
  ProjectDetailsDtoOutputAttachableInner({

    required  this.id,

    required  this.kind,

    required  this.status,

    required  this.startTime,

    required  this.projectTitle,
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
  unknownEnumValue: ProjectDetailsDtoOutputAttachableInnerKindEnum.unknownDefaultOpenApi,
  )


  final ProjectDetailsDtoOutputAttachableInnerKindEnum kind;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectDetailsDtoOutputAttachableInnerStatusEnum.unknownDefaultOpenApi,
  )


  final ProjectDetailsDtoOutputAttachableInnerStatusEnum status;



  @JsonKey(
    
    name: r'startTime',
    required: true,
    includeIfNull: false,
  )


  final DateTime startTime;



  @JsonKey(
    
    name: r'projectTitle',
    required: true,
    includeIfNull: false,
  )


  final String projectTitle;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectDetailsDtoOutputAttachableInner &&
      other.id == id &&
      other.kind == kind &&
      other.status == status &&
      other.startTime == startTime &&
      other.projectTitle == projectTitle;

    @override
    int get hashCode =>
        id.hashCode +
        kind.hashCode +
        status.hashCode +
        startTime.hashCode +
        projectTitle.hashCode;

  factory ProjectDetailsDtoOutputAttachableInner.fromJson(Map<String, dynamic> json) => _$ProjectDetailsDtoOutputAttachableInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectDetailsDtoOutputAttachableInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ProjectDetailsDtoOutputAttachableInnerKindEnum {
@JsonValue(r'consultation')
consultation(r'consultation'),
@JsonValue(r'session')
session(r'session'),
@JsonValue(r'touch_up')
touchUp(r'touch_up'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectDetailsDtoOutputAttachableInnerKindEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ProjectDetailsDtoOutputAttachableInnerStatusEnum {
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

const ProjectDetailsDtoOutputAttachableInnerStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


