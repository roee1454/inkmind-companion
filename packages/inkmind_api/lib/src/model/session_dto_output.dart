//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/session_dto_output_staff.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionDtoOutput {
  /// Returns a new [SessionDtoOutput] instance.
  SessionDtoOutput({

    required  this.accessToken,

     this.refreshToken,

    required  this.expiresIn,

    required  this.staff,
  });

  @JsonKey(
    
    name: r'accessToken',
    required: true,
    includeIfNull: false,
  )


  final String accessToken;



  @JsonKey(
    
    name: r'refreshToken',
    required: false,
    includeIfNull: false,
  )


  final String? refreshToken;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'expiresIn',
    required: true,
    includeIfNull: false,
  )


  final int expiresIn;



  @JsonKey(
    
    name: r'staff',
    required: true,
    includeIfNull: false,
  )


  final SessionDtoOutputStaff staff;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionDtoOutput &&
      other.accessToken == accessToken &&
      other.refreshToken == refreshToken &&
      other.expiresIn == expiresIn &&
      other.staff == staff;

    @override
    int get hashCode =>
        accessToken.hashCode +
        refreshToken.hashCode +
        expiresIn.hashCode +
        staff.hashCode;

  factory SessionDtoOutput.fromJson(Map<String, dynamic> json) => _$SessionDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$SessionDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

