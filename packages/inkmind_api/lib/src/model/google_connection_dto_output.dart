//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'google_connection_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GoogleConnectionDtoOutput {
  /// Returns a new [GoogleConnectionDtoOutput] instance.
  GoogleConnectionDtoOutput({

    required  this.staffId,

    required  this.staffName,

    required  this.email,

    required  this.picture,

    required  this.connectedAt,
  });

  @JsonKey(
    
    name: r'staffId',
    required: true,
    includeIfNull: false,
  )


  final String staffId;



  @JsonKey(
    
    name: r'staffName',
    required: true,
    includeIfNull: true,
  )


  final String? staffName;



  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: true,
  )


  final String? email;



  @JsonKey(
    
    name: r'picture',
    required: true,
    includeIfNull: true,
  )


  final String? picture;



  @JsonKey(
    
    name: r'connectedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime connectedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GoogleConnectionDtoOutput &&
      other.staffId == staffId &&
      other.staffName == staffName &&
      other.email == email &&
      other.picture == picture &&
      other.connectedAt == connectedAt;

    @override
    int get hashCode =>
        staffId.hashCode +
        (staffName == null ? 0 : staffName.hashCode) +
        (email == null ? 0 : email.hashCode) +
        (picture == null ? 0 : picture.hashCode) +
        connectedAt.hashCode;

  factory GoogleConnectionDtoOutput.fromJson(Map<String, dynamic> json) => _$GoogleConnectionDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$GoogleConnectionDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

