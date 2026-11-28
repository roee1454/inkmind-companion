//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/invite_verify_result_dto_output_staff.dart';
import 'package:json_annotation/json_annotation.dart';

part 'invite_verify_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InviteVerifyResultDtoOutput {
  /// Returns a new [InviteVerifyResultDtoOutput] instance.
  InviteVerifyResultDtoOutput({

    required  this.valid,

     this.reason,

     this.staff,
  });

  @JsonKey(
    
    name: r'valid',
    required: true,
    includeIfNull: false,
  )


  final bool valid;



  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  unknownEnumValue: InviteVerifyResultDtoOutputReasonEnum.unknownDefaultOpenApi,
  )


  final InviteVerifyResultDtoOutputReasonEnum? reason;



  @JsonKey(
    
    name: r'staff',
    required: false,
    includeIfNull: false,
  )


  final InviteVerifyResultDtoOutputStaff? staff;





    @override
    bool operator ==(Object other) => identical(this, other) || other is InviteVerifyResultDtoOutput &&
      other.valid == valid &&
      other.reason == reason &&
      other.staff == staff;

    @override
    int get hashCode =>
        valid.hashCode +
        reason.hashCode +
        staff.hashCode;

  factory InviteVerifyResultDtoOutput.fromJson(Map<String, dynamic> json) => _$InviteVerifyResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$InviteVerifyResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum InviteVerifyResultDtoOutputReasonEnum {
@JsonValue(r'not_found')
notFound(r'not_found'),
@JsonValue(r'already_accepted')
alreadyAccepted(r'already_accepted'),
@JsonValue(r'expired')
expired(r'expired'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const InviteVerifyResultDtoOutputReasonEnum(this.value);

final String value;

@override
String toString() => value;
}


