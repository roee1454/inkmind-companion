//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'pause_bot_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PauseBotDto {
  /// Returns a new [PauseBotDto] instance.
  PauseBotDto({

    required  this.until,
  });

  @JsonKey(
    
    name: r'until',
    required: true,
    includeIfNull: false,
  )


  final DateTime until;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PauseBotDto &&
      other.until == until;

    @override
    int get hashCode =>
        until.hashCode;

  factory PauseBotDto.fromJson(Map<String, dynamic> json) => _$PauseBotDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PauseBotDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

