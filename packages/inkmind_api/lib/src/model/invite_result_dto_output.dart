//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'invite_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InviteResultDtoOutput {
  /// Returns a new [InviteResultDtoOutput] instance.
  InviteResultDtoOutput({

    required  this.inviteUrl,

    required  this.emailSent,
  });

  @JsonKey(
    
    name: r'inviteUrl',
    required: true,
    includeIfNull: false,
  )


  final String inviteUrl;



  @JsonKey(
    
    name: r'emailSent',
    required: true,
    includeIfNull: false,
  )


  final bool emailSent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is InviteResultDtoOutput &&
      other.inviteUrl == inviteUrl &&
      other.emailSent == emailSent;

    @override
    int get hashCode =>
        inviteUrl.hashCode +
        emailSent.hashCode;

  factory InviteResultDtoOutput.fromJson(Map<String, dynamic> json) => _$InviteResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$InviteResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

