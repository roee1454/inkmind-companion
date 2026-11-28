//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'register_device_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RegisterDeviceDto {
  /// Returns a new [RegisterDeviceDto] instance.
  RegisterDeviceDto({

    required  this.platform,

    required  this.token,

     this.p256dh,

     this.auth,

     this.userAgent,
  });

  @JsonKey(
    
    name: r'platform',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RegisterDeviceDtoPlatformEnum.unknownDefaultOpenApi,
  )


  final RegisterDeviceDtoPlatformEnum platform;



  @JsonKey(
    
    name: r'token',
    required: true,
    includeIfNull: false,
  )


  final String token;



  @JsonKey(
    
    name: r'p256dh',
    required: false,
    includeIfNull: false,
  )


  final String? p256dh;



  @JsonKey(
    
    name: r'auth',
    required: false,
    includeIfNull: false,
  )


  final String? auth;



  @JsonKey(
    
    name: r'userAgent',
    required: false,
    includeIfNull: false,
  )


  final String? userAgent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RegisterDeviceDto &&
      other.platform == platform &&
      other.token == token &&
      other.p256dh == p256dh &&
      other.auth == auth &&
      other.userAgent == userAgent;

    @override
    int get hashCode =>
        platform.hashCode +
        token.hashCode +
        p256dh.hashCode +
        auth.hashCode +
        userAgent.hashCode;

  factory RegisterDeviceDto.fromJson(Map<String, dynamic> json) => _$RegisterDeviceDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterDeviceDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum RegisterDeviceDtoPlatformEnum {
@JsonValue(r'web_push')
webPush(r'web_push'),
@JsonValue(r'apns')
apns(r'apns'),
@JsonValue(r'fcm')
fcm(r'fcm'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RegisterDeviceDtoPlatformEnum(this.value);

final String value;

@override
String toString() => value;
}


