//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'code_requested_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CodeRequestedDtoOutput {
  /// Returns a new [CodeRequestedDtoOutput] instance.
  CodeRequestedDtoOutput({

    required  this.resendAfterSeconds,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'resendAfterSeconds',
    required: true,
    includeIfNull: false,
  )


  final int resendAfterSeconds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CodeRequestedDtoOutput &&
      other.resendAfterSeconds == resendAfterSeconds;

    @override
    int get hashCode =>
        resendAfterSeconds.hashCode;

  factory CodeRequestedDtoOutput.fromJson(Map<String, dynamic> json) => _$CodeRequestedDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$CodeRequestedDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

