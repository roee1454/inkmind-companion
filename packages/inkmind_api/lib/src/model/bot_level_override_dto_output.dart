//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_level_override_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotLevelOverrideDtoOutput {
  /// Returns a new [BotLevelOverrideDtoOutput] instance.
  BotLevelOverrideDtoOutput({

    required  this.level,
  });

  @JsonKey(
    
    name: r'level',
    required: true,
    includeIfNull: true,
  unknownEnumValue: BotLevelOverrideDtoOutputLevelEnum.unknownDefaultOpenApi,
  )


  final BotLevelOverrideDtoOutputLevelEnum? level;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotLevelOverrideDtoOutput &&
      other.level == level;

    @override
    int get hashCode =>
        (level == null ? 0 : level.hashCode);

  factory BotLevelOverrideDtoOutput.fromJson(Map<String, dynamic> json) => _$BotLevelOverrideDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$BotLevelOverrideDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotLevelOverrideDtoOutputLevelEnum {
@JsonValue(r'off')
off(r'off'),
@JsonValue(r'supervised')
supervised(r'supervised'),
@JsonValue(r'free')
free(r'free'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotLevelOverrideDtoOutputLevelEnum(this.value);

final String value;

@override
String toString() => value;
}


