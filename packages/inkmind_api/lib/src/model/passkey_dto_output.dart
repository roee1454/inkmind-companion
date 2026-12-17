//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'passkey_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasskeyDtoOutput {
  /// Returns a new [PasskeyDtoOutput] instance.
  PasskeyDtoOutput({

    required  this.id,

    required  this.deviceName,

    required  this.backedUp,

    required  this.createdAt,

    required  this.lastUsedAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'deviceName',
    required: true,
    includeIfNull: false,
  )


  final String deviceName;



  @JsonKey(
    
    name: r'backedUp',
    required: true,
    includeIfNull: false,
  )


  final bool backedUp;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'lastUsedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? lastUsedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasskeyDtoOutput &&
      other.id == id &&
      other.deviceName == deviceName &&
      other.backedUp == backedUp &&
      other.createdAt == createdAt &&
      other.lastUsedAt == lastUsedAt;

    @override
    int get hashCode =>
        id.hashCode +
        deviceName.hashCode +
        backedUp.hashCode +
        createdAt.hashCode +
        (lastUsedAt == null ? 0 : lastUsedAt.hashCode);

  factory PasskeyDtoOutput.fromJson(Map<String, dynamic> json) => _$PasskeyDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$PasskeyDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

