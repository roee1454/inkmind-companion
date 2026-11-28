//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/pipeline_dto_output_leads_without_project_inner.dart';
import 'package:inkmind_api/src/model/active_project_result_dto_output_active_project.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pipeline_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PipelineDtoOutput {
  /// Returns a new [PipelineDtoOutput] instance.
  PipelineDtoOutput({

    required  this.projects,

    required  this.leadsWithoutProject,
  });

  @JsonKey(
    
    name: r'projects',
    required: true,
    includeIfNull: false,
  )


  final List<ActiveProjectResultDtoOutputActiveProject> projects;



  @JsonKey(
    
    name: r'leadsWithoutProject',
    required: true,
    includeIfNull: false,
  )


  final List<PipelineDtoOutputLeadsWithoutProjectInner> leadsWithoutProject;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PipelineDtoOutput &&
      other.projects == projects &&
      other.leadsWithoutProject == leadsWithoutProject;

    @override
    int get hashCode =>
        projects.hashCode +
        leadsWithoutProject.hashCode;

  factory PipelineDtoOutput.fromJson(Map<String, dynamic> json) => _$PipelineDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$PipelineDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

