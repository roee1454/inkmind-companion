//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'connect_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectResultDtoOutput {
  /// Returns a new [ConnectResultDtoOutput] instance.
  ConnectResultDtoOutput({

    required  this.authUrl,
  });

  @JsonKey(
    
    name: r'authUrl',
    required: true,
    includeIfNull: false,
  )


  final String authUrl;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConnectResultDtoOutput &&
      other.authUrl == authUrl;

    @override
    int get hashCode =>
        authUrl.hashCode;

  factory ConnectResultDtoOutput.fromJson(Map<String, dynamic> json) => _$ConnectResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

