//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'test_push_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TestPushResultDtoOutput {
  /// Returns a new [TestPushResultDtoOutput] instance.
  TestPushResultDtoOutput({

    required  this.sent,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'sent',
    required: true,
    includeIfNull: false,
  )


  final int sent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TestPushResultDtoOutput &&
      other.sent == sent;

    @override
    int get hashCode =>
        sent.hashCode;

  factory TestPushResultDtoOutput.fromJson(Map<String, dynamic> json) => _$TestPushResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$TestPushResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

