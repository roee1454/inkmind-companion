//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'passkey_list_dto_output_items_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasskeyListDtoOutputItemsInner {
  /// Returns a new [PasskeyListDtoOutputItemsInner] instance.
  PasskeyListDtoOutputItemsInner({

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
    bool operator ==(Object other) => identical(this, other) || other is PasskeyListDtoOutputItemsInner &&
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

  factory PasskeyListDtoOutputItemsInner.fromJson(Map<String, dynamic> json) => _$PasskeyListDtoOutputItemsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$PasskeyListDtoOutputItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

