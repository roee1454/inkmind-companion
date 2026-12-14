//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_level_override_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotLevelOverrideDto {
  /// Returns a new [BotLevelOverrideDto] instance.
  BotLevelOverrideDto({

    required  this.level,
  });

  @JsonKey(
    
    name: r'level',
    required: true,
    includeIfNull: true,
  unknownEnumValue: BotLevelOverrideDtoLevelEnum.unknownDefaultOpenApi,
  )


  final BotLevelOverrideDtoLevelEnum? level;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotLevelOverrideDto &&
      other.level == level;

    @override
    int get hashCode =>
        (level == null ? 0 : level.hashCode);

  factory BotLevelOverrideDto.fromJson(Map<String, dynamic> json) => _$BotLevelOverrideDtoFromJson(json);

  Map<String, dynamic> toJson() => _$BotLevelOverrideDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotLevelOverrideDtoLevelEnum {
@JsonValue(r'off')
off(r'off'),
@JsonValue(r'supervised')
supervised(r'supervised'),
@JsonValue(r'free')
free(r'free'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotLevelOverrideDtoLevelEnum(this.value);

final String value;

@override
String toString() => value;
}


