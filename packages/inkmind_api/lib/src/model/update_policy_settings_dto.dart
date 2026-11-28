//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_policy_settings_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdatePolicySettingsDto {
  /// Returns a new [UpdatePolicySettingsDto] instance.
  UpdatePolicySettingsDto({

     this.paymentInstructions,

     this.reviewLink,

     this.cancellationCutoffHours,

     this.healthDeclarationFormUrl,

     this.healthDeclarationValidityMonths,

     this.depositRequired,

     this.depositAmount,
  });

  @JsonKey(
    
    name: r'paymentInstructions',
    required: false,
    includeIfNull: false,
  )


  final String? paymentInstructions;



  @JsonKey(
    
    name: r'reviewLink',
    required: false,
    includeIfNull: false,
  )


  final String? reviewLink;



          // minimum: 0
          // maximum: 8760
  @JsonKey(
    
    name: r'cancellationCutoffHours',
    required: false,
    includeIfNull: false,
  )


  final int? cancellationCutoffHours;



  @JsonKey(
    
    name: r'healthDeclarationFormUrl',
    required: false,
    includeIfNull: false,
  )


  final String? healthDeclarationFormUrl;



          // minimum: -1
          // maximum: 120
  @JsonKey(
    
    name: r'healthDeclarationValidityMonths',
    required: false,
    includeIfNull: false,
  )


  final int? healthDeclarationValidityMonths;



  @JsonKey(
    
    name: r'depositRequired',
    required: false,
    includeIfNull: false,
  )


  final bool? depositRequired;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'depositAmount',
    required: false,
    includeIfNull: false,
  )


  final int? depositAmount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdatePolicySettingsDto &&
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

  factory UpdatePolicySettingsDto.fromJson(Map<String, dynamic> json) => _$UpdatePolicySettingsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdatePolicySettingsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

