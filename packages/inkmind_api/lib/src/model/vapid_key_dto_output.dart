//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'vapid_key_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VapidKeyDtoOutput {
  /// Returns a new [VapidKeyDtoOutput] instance.
  VapidKeyDtoOutput({

    required  this.publicKey,
  });

  @JsonKey(
    
    name: r'publicKey',
    required: true,
    includeIfNull: true,
  )


  final String? publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is VapidKeyDtoOutput &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        (publicKey == null ? 0 : publicKey.hashCode);

  factory VapidKeyDtoOutput.fromJson(Map<String, dynamic> json) => _$VapidKeyDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$VapidKeyDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

