//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'approve_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ApproveDto {
  /// Returns a new [ApproveDto] instance.
  ApproveDto({

    required  this.clientId,

    required  this.redirectUri,

    required  this.codeChallenge,

    required  this.codeChallengeMethod,

     this.state,

     this.access,
  });

  @JsonKey(
    
    name: r'client_id',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



  @JsonKey(
    
    name: r'redirect_uri',
    required: true,
    includeIfNull: false,
  )


  final String redirectUri;



  @JsonKey(
    
    name: r'code_challenge',
    required: true,
    includeIfNull: false,
  )


  final String codeChallenge;



  @JsonKey(
    
    name: r'code_challenge_method',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ApproveDtoCodeChallengeMethodEnum.unknownDefaultOpenApi,
  )


  final ApproveDtoCodeChallengeMethodEnum codeChallengeMethod;



  @JsonKey(
    
    name: r'state',
    required: false,
    includeIfNull: false,
  )


  final String? state;



  @JsonKey(
    
    name: r'access',
    required: false,
    includeIfNull: false,
  unknownEnumValue: ApproveDtoAccessEnum.unknownDefaultOpenApi,
  )


  final ApproveDtoAccessEnum? access;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ApproveDto &&
      other.clientId == clientId &&
      other.redirectUri == redirectUri &&
      other.codeChallenge == codeChallenge &&
      other.codeChallengeMethod == codeChallengeMethod &&
      other.state == state &&
      other.access == access;

    @override
    int get hashCode =>
        clientId.hashCode +
        redirectUri.hashCode +
        codeChallenge.hashCode +
        codeChallengeMethod.hashCode +
        state.hashCode +
        access.hashCode;

  factory ApproveDto.fromJson(Map<String, dynamic> json) => _$ApproveDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ApproveDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ApproveDtoCodeChallengeMethodEnum {
@JsonValue(r'S256')
s256(r'S256'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ApproveDtoCodeChallengeMethodEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ApproveDtoAccessEnum {
@JsonValue(r'read')
read(r'read'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ApproveDtoAccessEnum(this.value);

final String value;

@override
String toString() => value;
}


