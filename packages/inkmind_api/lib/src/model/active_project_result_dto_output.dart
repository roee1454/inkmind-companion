//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/active_project_result_dto_output_active.dart';
import 'package:json_annotation/json_annotation.dart';

part 'active_project_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActiveProjectResultDtoOutput {
  /// Returns a new [ActiveProjectResultDtoOutput] instance.
  ActiveProjectResultDtoOutput({

    required  this.active,
  });

  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: true,
  )


  final ActiveProjectResultDtoOutputActive? active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ActiveProjectResultDtoOutput &&
      other.active == active;

    @override
    int get hashCode =>
        (active == null ? 0 : active.hashCode);

  factory ActiveProjectResultDtoOutput.fromJson(Map<String, dynamic> json) => _$ActiveProjectResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ActiveProjectResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

