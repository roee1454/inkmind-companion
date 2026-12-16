//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/project_details_dto_output_files_inspiration_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'project_details_dto_output_files.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectDetailsDtoOutputFiles {
  /// Returns a new [ProjectDetailsDtoOutputFiles] instance.
  ProjectDetailsDtoOutputFiles({

    required  this.inspiration,

    required  this.receipts,
  });

  @JsonKey(
    
    name: r'inspiration',
    required: true,
    includeIfNull: false,
  )


  final List<ProjectDetailsDtoOutputFilesInspirationInner> inspiration;



  @JsonKey(
    
    name: r'receipts',
    required: true,
    includeIfNull: false,
  )


  final List<ProjectDetailsDtoOutputFilesInspirationInner> receipts;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectDetailsDtoOutputFiles &&
      other.inspiration == inspiration &&
      other.receipts == receipts;

    @override
    int get hashCode =>
        inspiration.hashCode +
        receipts.hashCode;

  factory ProjectDetailsDtoOutputFiles.fromJson(Map<String, dynamic> json) => _$ProjectDetailsDtoOutputFilesFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectDetailsDtoOutputFilesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

