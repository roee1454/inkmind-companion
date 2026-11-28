//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bootstrap_status_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BootstrapStatusDtoOutput {
  /// Returns a new [BootstrapStatusDtoOutput] instance.
  BootstrapStatusDtoOutput({

    required  this.needsBootstrap,
  });

  @JsonKey(
    
    name: r'needsBootstrap',
    required: true,
    includeIfNull: false,
  )


  final bool needsBootstrap;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BootstrapStatusDtoOutput &&
      other.needsBootstrap == needsBootstrap;

    @override
    int get hashCode =>
        needsBootstrap.hashCode;

  factory BootstrapStatusDtoOutput.fromJson(Map<String, dynamic> json) => _$BootstrapStatusDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$BootstrapStatusDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

