//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'approve_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ApproveResultDtoOutput {
  /// Returns a new [ApproveResultDtoOutput] instance.
  ApproveResultDtoOutput({

    required  this.redirectUrl,
  });

  @JsonKey(
    
    name: r'redirectUrl',
    required: true,
    includeIfNull: false,
  )


  final String redirectUrl;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ApproveResultDtoOutput &&
      other.redirectUrl == redirectUrl;

    @override
    int get hashCode =>
        redirectUrl.hashCode;

  factory ApproveResultDtoOutput.fromJson(Map<String, dynamic> json) => _$ApproveResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ApproveResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

