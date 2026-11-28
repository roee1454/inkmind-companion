//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'whats_app_settings_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WhatsAppSettingsDtoOutput {
  /// Returns a new [WhatsAppSettingsDtoOutput] instance.
  WhatsAppSettingsDtoOutput({

    required  this.phoneNumberId,

    required  this.businessAccountId,

    required  this.verifyToken,

    required  this.hasAccessToken,

    required  this.hasAppSecret,

    required  this.hasPhoneNumberId,

    required  this.hasBusinessAccountId,

    required  this.hasVerifyToken,
  });

  @JsonKey(
    
    name: r'phoneNumberId',
    required: true,
    includeIfNull: false,
  )


  final String phoneNumberId;



  @JsonKey(
    
    name: r'businessAccountId',
    required: true,
    includeIfNull: false,
  )


  final String businessAccountId;



  @JsonKey(
    
    name: r'verifyToken',
    required: true,
    includeIfNull: false,
  )


  final String verifyToken;



  @JsonKey(
    
    name: r'hasAccessToken',
    required: true,
    includeIfNull: false,
  )


  final bool hasAccessToken;



  @JsonKey(
    
    name: r'hasAppSecret',
    required: true,
    includeIfNull: false,
  )


  final bool hasAppSecret;



  @JsonKey(
    
    name: r'hasPhoneNumberId',
    required: true,
    includeIfNull: false,
  )


  final bool hasPhoneNumberId;



  @JsonKey(
    
    name: r'hasBusinessAccountId',
    required: true,
    includeIfNull: false,
  )


  final bool hasBusinessAccountId;



  @JsonKey(
    
    name: r'hasVerifyToken',
    required: true,
    includeIfNull: false,
  )


  final bool hasVerifyToken;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WhatsAppSettingsDtoOutput &&
      other.phoneNumberId == phoneNumberId &&
      other.businessAccountId == businessAccountId &&
      other.verifyToken == verifyToken &&
      other.hasAccessToken == hasAccessToken &&
      other.hasAppSecret == hasAppSecret &&
      other.hasPhoneNumberId == hasPhoneNumberId &&
      other.hasBusinessAccountId == hasBusinessAccountId &&
      other.hasVerifyToken == hasVerifyToken;

    @override
    int get hashCode =>
        phoneNumberId.hashCode +
        businessAccountId.hashCode +
        verifyToken.hashCode +
        hasAccessToken.hashCode +
        hasAppSecret.hashCode +
        hasPhoneNumberId.hashCode +
        hasBusinessAccountId.hashCode +
        hasVerifyToken.hashCode;

  factory WhatsAppSettingsDtoOutput.fromJson(Map<String, dynamic> json) => _$WhatsAppSettingsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$WhatsAppSettingsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

