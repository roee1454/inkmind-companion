//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'connection_status_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectionStatusDtoOutput {
  /// Returns a new [ConnectionStatusDtoOutput] instance.
  ConnectionStatusDtoOutput({

    required  this.configured,
  });

  @JsonKey(
    
    name: r'configured',
    required: true,
    includeIfNull: false,
  )


  final bool configured;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConnectionStatusDtoOutput &&
      other.configured == configured;

    @override
    int get hashCode =>
        configured.hashCode;

  factory ConnectionStatusDtoOutput.fromJson(Map<String, dynamic> json) => _$ConnectionStatusDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectionStatusDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

