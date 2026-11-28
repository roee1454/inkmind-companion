//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'create_closures_batch_dto_items_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateClosuresBatchDtoItemsInner {
  /// Returns a new [CreateClosuresBatchDtoItemsInner] instance.
  CreateClosuresBatchDtoItemsInner({

    required  this.date,

     this.reason,

     this.isRecurring,

     this.source_,
  });

  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: false,
  )


  final String date;



  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;



  @JsonKey(
    
    name: r'isRecurring',
    required: false,
    includeIfNull: false,
  )


  final bool? isRecurring;



  @JsonKey(
    
    name: r'source',
    required: false,
    includeIfNull: false,
  unknownEnumValue: CreateClosuresBatchDtoItemsInnerSource_Enum.unknownDefaultOpenApi,
  )


  final CreateClosuresBatchDtoItemsInnerSource_Enum? source_;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateClosuresBatchDtoItemsInner &&
      other.date == date &&
      other.reason == reason &&
      other.isRecurring == isRecurring &&
      other.source_ == source_;

    @override
    int get hashCode =>
        date.hashCode +
        reason.hashCode +
        isRecurring.hashCode +
        source_.hashCode;

  factory CreateClosuresBatchDtoItemsInner.fromJson(Map<String, dynamic> json) => _$CreateClosuresBatchDtoItemsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$CreateClosuresBatchDtoItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CreateClosuresBatchDtoItemsInnerSource_Enum {
@JsonValue(r'manual')
manual(r'manual'),
@JsonValue(r'hebcal')
hebcal(r'hebcal'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CreateClosuresBatchDtoItemsInnerSource_Enum(this.value);

final String value;

@override
String toString() => value;
}


