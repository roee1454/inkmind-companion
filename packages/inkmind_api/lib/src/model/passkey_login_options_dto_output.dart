//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'passkey_login_options_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasskeyLoginOptionsDtoOutput {
  /// Returns a new [PasskeyLoginOptionsDtoOutput] instance.
  PasskeyLoginOptionsDtoOutput({

    required  this.challengeId,

    required  this.options,
  });

  @JsonKey(
    
    name: r'challengeId',
    required: true,
    includeIfNull: false,
  )


  final String challengeId;



  @JsonKey(
    
    name: r'options',
    required: true,
    includeIfNull: false,
  )


  final Map<String, Object> options;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasskeyLoginOptionsDtoOutput &&
      other.challengeId == challengeId &&
      other.options == options;

    @override
    int get hashCode =>
        challengeId.hashCode +
        options.hashCode;

  factory PasskeyLoginOptionsDtoOutput.fromJson(Map<String, dynamic> json) => _$PasskeyLoginOptionsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$PasskeyLoginOptionsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

