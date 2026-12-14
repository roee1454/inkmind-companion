//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'dev_tools_status_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DevToolsStatusDtoOutput {
  /// Returns a new [DevToolsStatusDtoOutput] instance.
  DevToolsStatusDtoOutput({

    required  this.enabled,
  });

  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DevToolsStatusDtoOutput &&
      other.enabled == enabled;

    @override
    int get hashCode =>
        enabled.hashCode;

  factory DevToolsStatusDtoOutput.fromJson(Map<String, dynamic> json) => _$DevToolsStatusDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$DevToolsStatusDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

