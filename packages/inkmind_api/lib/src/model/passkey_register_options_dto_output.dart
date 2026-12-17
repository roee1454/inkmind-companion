//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'passkey_register_options_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasskeyRegisterOptionsDtoOutput {
  /// Returns a new [PasskeyRegisterOptionsDtoOutput] instance.
  PasskeyRegisterOptionsDtoOutput({

    required  this.options,
  });

  @JsonKey(
    
    name: r'options',
    required: true,
    includeIfNull: false,
  )


  final Map<String, Object> options;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasskeyRegisterOptionsDtoOutput &&
      other.options == options;

    @override
    int get hashCode =>
        options.hashCode;

  factory PasskeyRegisterOptionsDtoOutput.fromJson(Map<String, dynamic> json) => _$PasskeyRegisterOptionsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$PasskeyRegisterOptionsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

