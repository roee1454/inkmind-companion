//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/project_details_dto_output_files.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_other_projects_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_customer.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_reschedules_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_timeline_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_attachable_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'project_moved_to_artist_dto_output_project.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectMovedToArtistDtoOutputProject {
  /// Returns a new [ProjectMovedToArtistDtoOutputProject] instance.
  ProjectMovedToArtistDtoOutputProject({

    required  this.id,

    required  this.title,

    required  this.stage,

    required  this.stageChangedAt,

    required  this.lostReason,

    required  this.lostNote,

    required  this.quoteMin,

    required  this.quoteMax,

    required  this.estimatedSessions,

    required  this.customer,

    required  this.canManage,

    required  this.timeline,

    required  this.otherProjects,

    required  this.attachable,

    required  this.primaryStaffId,

    required  this.reschedules,

    required  this.files,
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
  unknownEnumValue: ProjectMovedToArtistDtoOutputProjectStageEnum.unknownDefaultOpenApi,
  )


  final ProjectMovedToArtistDtoOutputProjectStageEnum stage;



  @JsonKey(
    
    name: r'stageChangedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? stageChangedAt;



  @JsonKey(
    
    name: r'lostReason',
    required: true,
    includeIfNull: true,
  unknownEnumValue: ProjectMovedToArtistDtoOutputProjectLostReasonEnum.unknownDefaultOpenApi,
  )


  final ProjectMovedToArtistDtoOutputProjectLostReasonEnum? lostReason;



  @JsonKey(
    
    name: r'lostNote',
    required: true,
    includeIfNull: true,
  )


  final String? lostNote;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'quoteMin',
    required: true,
    includeIfNull: true,
  )


  final int? quoteMin;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'quoteMax',
    required: true,
    includeIfNull: true,
  )


  final int? quoteMax;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'estimatedSessions',
    required: true,
    includeIfNull: true,
  )


  final int? estimatedSessions;



  @JsonKey(
    
    name: r'customer',
    required: true,
    includeIfNull: false,
  )


  final ProjectDetailsDtoOutputCustomer customer;



  @JsonKey(
    
    name: r'canManage',
    required: true,
    includeIfNull: false,
  )


  final bool canManage;



  @JsonKey(
    
    name: r'timeline',
    required: true,
    includeIfNull: false,
  )


  final List<ProjectDetailsDtoOutputTimelineInner> timeline;



  @JsonKey(
    
    name: r'otherProjects',
    required: true,
    includeIfNull: false,
  )


  final List<ProjectDetailsDtoOutputOtherProjectsInner> otherProjects;



  @JsonKey(
    
    name: r'attachable',
    required: true,
    includeIfNull: false,
  )


  final List<ProjectDetailsDtoOutputAttachableInner> attachable;



  @JsonKey(
    
    name: r'primaryStaffId',
    required: true,
    includeIfNull: true,
  )


  final String? primaryStaffId;



  @JsonKey(
    
    name: r'reschedules',
    required: true,
    includeIfNull: false,
  )


  final List<ProjectDetailsDtoOutputReschedulesInner> reschedules;



  @JsonKey(
    
    name: r'files',
    required: true,
    includeIfNull: false,
  )


  final ProjectDetailsDtoOutputFiles files;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectMovedToArtistDtoOutputProject &&
      other.id == id &&
      other.title == title &&
      other.stage == stage &&
      other.stageChangedAt == stageChangedAt &&
      other.lostReason == lostReason &&
      other.lostNote == lostNote &&
      other.quoteMin == quoteMin &&
      other.quoteMax == quoteMax &&
      other.estimatedSessions == estimatedSessions &&
      other.customer == customer &&
      other.canManage == canManage &&
      other.timeline == timeline &&
      other.otherProjects == otherProjects &&
      other.attachable == attachable &&
      other.primaryStaffId == primaryStaffId &&
      other.reschedules == reschedules &&
      other.files == files;

    @override
    int get hashCode =>
        id.hashCode +
        title.hashCode +
        stage.hashCode +
        (stageChangedAt == null ? 0 : stageChangedAt.hashCode) +
        (lostReason == null ? 0 : lostReason.hashCode) +
        (lostNote == null ? 0 : lostNote.hashCode) +
        (quoteMin == null ? 0 : quoteMin.hashCode) +
        (quoteMax == null ? 0 : quoteMax.hashCode) +
        (estimatedSessions == null ? 0 : estimatedSessions.hashCode) +
        customer.hashCode +
        canManage.hashCode +
        timeline.hashCode +
        otherProjects.hashCode +
        attachable.hashCode +
        (primaryStaffId == null ? 0 : primaryStaffId.hashCode) +
        reschedules.hashCode +
        files.hashCode;

  factory ProjectMovedToArtistDtoOutputProject.fromJson(Map<String, dynamic> json) => _$ProjectMovedToArtistDtoOutputProjectFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectMovedToArtistDtoOutputProjectToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ProjectMovedToArtistDtoOutputProjectStageEnum {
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

const ProjectMovedToArtistDtoOutputProjectStageEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ProjectMovedToArtistDtoOutputProjectLostReasonEnum {
@JsonValue(r'price')
price(r'price'),
@JsonValue(r'no_response')
noResponse(r'no_response'),
@JsonValue(r'chose_other_studio')
choseOtherStudio(r'chose_other_studio'),
@JsonValue(r'customer_cancelled')
customerCancelled(r'customer_cancelled'),
@JsonValue(r'no_show')
noShow(r'no_show'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectMovedToArtistDtoOutputProjectLostReasonEnum(this.value);

final String value;

@override
String toString() => value;
}


