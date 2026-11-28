//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'device_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeviceDtoOutput {
  /// Returns a new [DeviceDtoOutput] instance.
  DeviceDtoOutput({

    required  this.id,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeviceDtoOutput &&
      other.id == id;

    @override
    int get hashCode =>
        id.hashCode;

  factory DeviceDtoOutput.fromJson(Map<String, dynamic> json) => _$DeviceDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

