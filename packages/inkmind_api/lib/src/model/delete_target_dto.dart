//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'delete_target_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeleteTargetDto {
  /// Returns a new [DeleteTargetDto] instance.
  DeleteTargetDto({

    required  this.collection,

    required  this.id,
  });

  @JsonKey(
    
    name: r'collection',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DeleteTargetDtoCollectionEnum.unknownDefaultOpenApi,
  )


  final DeleteTargetDtoCollectionEnum collection;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeleteTargetDto &&
      other.collection == collection &&
      other.id == id;

    @override
    int get hashCode =>
        collection.hashCode +
        id.hashCode;

  factory DeleteTargetDto.fromJson(Map<String, dynamic> json) => _$DeleteTargetDtoFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteTargetDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum DeleteTargetDtoCollectionEnum {
@JsonValue(r'customers')
customers(r'customers'),
@JsonValue(r'appointments')
appointments(r'appointments'),
@JsonValue(r'conversations')
conversations(r'conversations'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DeleteTargetDtoCollectionEnum(this.value);

final String value;

@override
String toString() => value;
}


