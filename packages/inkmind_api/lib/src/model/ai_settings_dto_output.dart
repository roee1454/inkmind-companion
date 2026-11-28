//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'ai_settings_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AiSettingsDtoOutput {
  /// Returns a new [AiSettingsDtoOutput] instance.
  AiSettingsDtoOutput({

    required  this.aiEnabled,

    required  this.temperature,

    required  this.maxTokens,

    required  this.systemInstructions,
  });

  @JsonKey(
    
    name: r'aiEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool aiEnabled;



  @JsonKey(
    
    name: r'temperature',
    required: true,
    includeIfNull: false,
  )


  final num temperature;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'maxTokens',
    required: true,
    includeIfNull: true,
  )


  final int? maxTokens;



  @JsonKey(
    
    name: r'systemInstructions',
    required: true,
    includeIfNull: true,
  )


  final String? systemInstructions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AiSettingsDtoOutput &&
      other.aiEnabled == aiEnabled &&
      other.temperature == temperature &&
      other.maxTokens == maxTokens &&
      other.systemInstructions == systemInstructions;

    @override
    int get hashCode =>
        aiEnabled.hashCode +
        temperature.hashCode +
        (maxTokens == null ? 0 : maxTokens.hashCode) +
        (systemInstructions == null ? 0 : systemInstructions.hashCode);

  factory AiSettingsDtoOutput.fromJson(Map<String, dynamic> json) => _$AiSettingsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$AiSettingsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

