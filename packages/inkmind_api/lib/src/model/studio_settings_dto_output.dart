//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'studio_settings_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StudioSettingsDtoOutput {
  /// Returns a new [StudioSettingsDtoOutput] instance.
  StudioSettingsDtoOutput({

    required  this.studioName,

    required  this.timezone,

    required  this.currency,

    required  this.address,

    required  this.logoUrl,

    required  this.onboardingCompleted,
  });

  @JsonKey(
    
    name: r'studioName',
    required: true,
    includeIfNull: false,
  )


  final String studioName;



  @JsonKey(
    
    name: r'timezone',
    required: true,
    includeIfNull: false,
  )


  final String timezone;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'address',
    required: true,
    includeIfNull: true,
  )


  final String? address;



  @JsonKey(
    
    name: r'logoUrl',
    required: true,
    includeIfNull: true,
  )


  final String? logoUrl;



  @JsonKey(
    
    name: r'onboardingCompleted',
    required: true,
    includeIfNull: false,
  )


  final bool onboardingCompleted;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StudioSettingsDtoOutput &&
      other.studioName == studioName &&
      other.timezone == timezone &&
      other.currency == currency &&
      other.address == address &&
      other.logoUrl == logoUrl &&
      other.onboardingCompleted == onboardingCompleted;

    @override
    int get hashCode =>
        studioName.hashCode +
        timezone.hashCode +
        currency.hashCode +
        (address == null ? 0 : address.hashCode) +
        (logoUrl == null ? 0 : logoUrl.hashCode) +
        onboardingCompleted.hashCode;

  factory StudioSettingsDtoOutput.fromJson(Map<String, dynamic> json) => _$StudioSettingsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$StudioSettingsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

