//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'test_connection_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TestConnectionDtoOutput {
  /// Returns a new [TestConnectionDtoOutput] instance.
  TestConnectionDtoOutput({

    required  this.displayPhoneNumber,

    required  this.verifiedName,
  });

  @JsonKey(
    
    name: r'displayPhoneNumber',
    required: true,
    includeIfNull: false,
  )


  final String displayPhoneNumber;



  @JsonKey(
    
    name: r'verifiedName',
    required: true,
    includeIfNull: false,
  )


  final String verifiedName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TestConnectionDtoOutput &&
      other.displayPhoneNumber == displayPhoneNumber &&
      other.verifiedName == verifiedName;

    @override
    int get hashCode =>
        displayPhoneNumber.hashCode +
        verifiedName.hashCode;

  factory TestConnectionDtoOutput.fromJson(Map<String, dynamic> json) => _$TestConnectionDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$TestConnectionDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

