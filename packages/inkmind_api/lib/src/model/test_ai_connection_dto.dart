//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'test_ai_connection_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TestAiConnectionDto {
  /// Returns a new [TestAiConnectionDto] instance.
  TestAiConnectionDto({

    required  this.temperature,

     this.maxTokens,
  });

          // minimum: 0
          // maximum: 2
  @JsonKey(
    
    name: r'temperature',
    required: true,
    includeIfNull: false,
  )


  final num temperature;



          // minimum: 1
          // maximum: 200000
  @JsonKey(
    
    name: r'maxTokens',
    required: false,
    includeIfNull: false,
  )


  final int? maxTokens;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TestAiConnectionDto &&
      other.temperature == temperature &&
      other.maxTokens == maxTokens;

    @override
    int get hashCode =>
        temperature.hashCode +
        (maxTokens == null ? 0 : maxTokens.hashCode);

  factory TestAiConnectionDto.fromJson(Map<String, dynamic> json) => _$TestAiConnectionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TestAiConnectionDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

