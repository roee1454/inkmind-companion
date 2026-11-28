//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'create_closure_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateClosureDto {
  /// Returns a new [CreateClosureDto] instance.
  CreateClosureDto({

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
  unknownEnumValue: CreateClosureDtoSource_Enum.unknownDefaultOpenApi,
  )


  final CreateClosureDtoSource_Enum? source_;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateClosureDto &&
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

  factory CreateClosureDto.fromJson(Map<String, dynamic> json) => _$CreateClosureDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateClosureDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CreateClosureDtoSource_Enum {
@JsonValue(r'manual')
manual(r'manual'),
@JsonValue(r'hebcal')
hebcal(r'hebcal'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CreateClosureDtoSource_Enum(this.value);

final String value;

@override
String toString() => value;
}


