//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'seen_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SeenResultDtoOutput {
  /// Returns a new [SeenResultDtoOutput] instance.
  SeenResultDtoOutput({

    required  this.readNotifications,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'readNotifications',
    required: true,
    includeIfNull: false,
  )


  final int readNotifications;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SeenResultDtoOutput &&
      other.readNotifications == readNotifications;

    @override
    int get hashCode =>
        readNotifications.hashCode;

  factory SeenResultDtoOutput.fromJson(Map<String, dynamic> json) => _$SeenResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$SeenResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

