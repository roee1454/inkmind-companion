//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'onboarding_gap_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OnboardingGapDtoOutput {
  /// Returns a new [OnboardingGapDtoOutput] instance.
  OnboardingGapDtoOutput({

    required  this.step,

    required  this.message,
  });

          // minimum: 1
          // maximum: 4
  @JsonKey(
    
    name: r'step',
    required: true,
    includeIfNull: false,
  )


  final int step;



  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OnboardingGapDtoOutput &&
      other.step == step &&
      other.message == message;

    @override
    int get hashCode =>
        step.hashCode +
        message.hashCode;

  factory OnboardingGapDtoOutput.fromJson(Map<String, dynamic> json) => _$OnboardingGapDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$OnboardingGapDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

