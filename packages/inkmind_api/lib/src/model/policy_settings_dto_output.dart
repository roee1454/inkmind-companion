//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'policy_settings_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PolicySettingsDtoOutput {
  /// Returns a new [PolicySettingsDtoOutput] instance.
  PolicySettingsDtoOutput({

    required  this.paymentInstructions,

    required  this.reviewLink,

    required  this.cancellationCutoffHours,

    required  this.healthDeclarationFormUrl,

    required  this.healthDeclarationValidityMonths,

    required  this.depositRequired,

    required  this.depositAmount,
  });

  @JsonKey(
    
    name: r'paymentInstructions',
    required: true,
    includeIfNull: true,
  )


  final String? paymentInstructions;



  @JsonKey(
    
    name: r'reviewLink',
    required: true,
    includeIfNull: true,
  )


  final String? reviewLink;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'cancellationCutoffHours',
    required: true,
    includeIfNull: false,
  )


  final int cancellationCutoffHours;



  @JsonKey(
    
    name: r'healthDeclarationFormUrl',
    required: true,
    includeIfNull: true,
  )


  final String? healthDeclarationFormUrl;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'healthDeclarationValidityMonths',
    required: true,
    includeIfNull: false,
  )


  final int healthDeclarationValidityMonths;



  @JsonKey(
    
    name: r'depositRequired',
    required: true,
    includeIfNull: false,
  )


  final bool depositRequired;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'depositAmount',
    required: true,
    includeIfNull: true,
  )


  final int? depositAmount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PolicySettingsDtoOutput &&
      other.paymentInstructions == paymentInstructions &&
      other.reviewLink == reviewLink &&
      other.cancellationCutoffHours == cancellationCutoffHours &&
      other.healthDeclarationFormUrl == healthDeclarationFormUrl &&
      other.healthDeclarationValidityMonths == healthDeclarationValidityMonths &&
      other.depositRequired == depositRequired &&
      other.depositAmount == depositAmount;

    @override
    int get hashCode =>
        (paymentInstructions == null ? 0 : paymentInstructions.hashCode) +
        (reviewLink == null ? 0 : reviewLink.hashCode) +
        cancellationCutoffHours.hashCode +
        (healthDeclarationFormUrl == null ? 0 : healthDeclarationFormUrl.hashCode) +
        healthDeclarationValidityMonths.hashCode +
        depositRequired.hashCode +
        (depositAmount == null ? 0 : depositAmount.hashCode);

  factory PolicySettingsDtoOutput.fromJson(Map<String, dynamic> json) => _$PolicySettingsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$PolicySettingsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

