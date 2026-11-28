//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_ai_settings_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateAiSettingsDto {
  /// Returns a new [UpdateAiSettingsDto] instance.
  UpdateAiSettingsDto({

     this.aiEnabled,

     this.temperature,

     this.maxTokens,

     this.systemInstructions,
  });

  @JsonKey(
    
    name: r'aiEnabled',
    required: false,
    includeIfNull: false,
  )


  final bool? aiEnabled;



          // minimum: 0
          // maximum: 2
  @JsonKey(
    
    name: r'temperature',
    required: false,
    includeIfNull: false,
  )


  final num? temperature;



          // minimum: 1
          // maximum: 200000
  @JsonKey(
    
    name: r'maxTokens',
    required: false,
    includeIfNull: false,
  )


  final int? maxTokens;



  @JsonKey(
    
    name: r'systemInstructions',
    required: false,
    includeIfNull: false,
  )


  final String? systemInstructions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateAiSettingsDto &&
      other.aiEnabled == aiEnabled &&
      other.temperature == temperature &&
      other.maxTokens == maxTokens &&
      other.systemInstructions == systemInstructions;

    @override
    int get hashCode =>
        aiEnabled.hashCode +
        temperature.hashCode +
        (maxTokens == null ? 0 : maxTokens.hashCode) +
        systemInstructions.hashCode;

  factory UpdateAiSettingsDto.fromJson(Map<String, dynamic> json) => _$UpdateAiSettingsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateAiSettingsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

