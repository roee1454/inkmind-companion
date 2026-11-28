//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'test_ai_connection_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TestAiConnectionResultDtoOutput {
  /// Returns a new [TestAiConnectionResultDtoOutput] instance.
  TestAiConnectionResultDtoOutput({

    required  this.sample,
  });

  @JsonKey(
    
    name: r'sample',
    required: true,
    includeIfNull: false,
  )


  final String sample;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TestAiConnectionResultDtoOutput &&
      other.sample == sample;

    @override
    int get hashCode =>
        sample.hashCode;

  factory TestAiConnectionResultDtoOutput.fromJson(Map<String, dynamic> json) => _$TestAiConnectionResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$TestAiConnectionResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

