//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/setup_dto_output_steps_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'setup_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SetupDtoOutput {
  /// Returns a new [SetupDtoOutput] instance.
  SetupDtoOutput({

    required  this.steps,

    required  this.stage,

    required  this.botReady,

    required  this.cardDismissed,
  });

  @JsonKey(
    
    name: r'steps',
    required: true,
    includeIfNull: false,
  )


  final List<SetupDtoOutputStepsInner> steps;



          // minimum: 1
          // maximum: 3
  @JsonKey(
    
    name: r'stage',
    required: true,
    includeIfNull: true,
  )


  final int? stage;



  @JsonKey(
    
    name: r'botReady',
    required: true,
    includeIfNull: false,
  )


  final bool botReady;



  @JsonKey(
    
    name: r'cardDismissed',
    required: true,
    includeIfNull: false,
  )


  final bool cardDismissed;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SetupDtoOutput &&
      other.steps == steps &&
      other.stage == stage &&
      other.botReady == botReady &&
      other.cardDismissed == cardDismissed;

    @override
    int get hashCode =>
        steps.hashCode +
        (stage == null ? 0 : stage.hashCode) +
        botReady.hashCode +
        cardDismissed.hashCode;

  factory SetupDtoOutput.fromJson(Map<String, dynamic> json) => _$SetupDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$SetupDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

