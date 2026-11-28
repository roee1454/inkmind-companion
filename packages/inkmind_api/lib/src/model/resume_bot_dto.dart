//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'resume_bot_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ResumeBotDto {
  /// Returns a new [ResumeBotDto] instance.
  ResumeBotDto({

     this.instruction,

     this.triggerTurn,
  });

  @JsonKey(
    
    name: r'instruction',
    required: false,
    includeIfNull: false,
  )


  final String? instruction;



  @JsonKey(
    
    name: r'triggerTurn',
    required: false,
    includeIfNull: false,
  )


  final bool? triggerTurn;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ResumeBotDto &&
      other.instruction == instruction &&
      other.triggerTurn == triggerTurn;

    @override
    int get hashCode =>
        instruction.hashCode +
        triggerTurn.hashCode;

  factory ResumeBotDto.fromJson(Map<String, dynamic> json) => _$ResumeBotDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ResumeBotDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

