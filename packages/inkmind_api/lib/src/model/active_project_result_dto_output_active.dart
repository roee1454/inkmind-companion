//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/active_project_result_dto_output_active_project.dart';
import 'package:json_annotation/json_annotation.dart';

part 'active_project_result_dto_output_active.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActiveProjectResultDtoOutputActive {
  /// Returns a new [ActiveProjectResultDtoOutputActive] instance.
  ActiveProjectResultDtoOutputActive({

    required  this.project,

    required  this.otherOpen,
  });

  @JsonKey(
    
    name: r'project',
    required: true,
    includeIfNull: false,
  )


  final ActiveProjectResultDtoOutputActiveProject project;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'otherOpen',
    required: true,
    includeIfNull: false,
  )


  final int otherOpen;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ActiveProjectResultDtoOutputActive &&
      other.project == project &&
      other.otherOpen == otherOpen;

    @override
    int get hashCode =>
        project.hashCode +
        otherOpen.hashCode;

  factory ActiveProjectResultDtoOutputActive.fromJson(Map<String, dynamic> json) => _$ActiveProjectResultDtoOutputActiveFromJson(json);

  Map<String, dynamic> toJson() => _$ActiveProjectResultDtoOutputActiveToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

