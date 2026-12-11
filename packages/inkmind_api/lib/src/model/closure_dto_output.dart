//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'closure_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClosureDtoOutput {
  /// Returns a new [ClosureDtoOutput] instance.
  ClosureDtoOutput({

    required  this.id,

    required  this.date,

    required  this.reason,

    required  this.isRecurring,

    required  this.source_,

    required  this.holidayKey,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: false,
  )


  final String date;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: true,
  )


  final String? reason;



  @JsonKey(
    
    name: r'isRecurring',
    required: true,
    includeIfNull: false,
  )


  final bool isRecurring;



  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ClosureDtoOutputSource_Enum.unknownDefaultOpenApi,
  )


  final ClosureDtoOutputSource_Enum source_;



  @JsonKey(
    
    name: r'holidayKey',
    required: true,
    includeIfNull: true,
  )


  final String? holidayKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClosureDtoOutput &&
      other.id == id &&
      other.date == date &&
      other.reason == reason &&
      other.isRecurring == isRecurring &&
      other.source_ == source_ &&
      other.holidayKey == holidayKey;

    @override
    int get hashCode =>
        id.hashCode +
        date.hashCode +
        (reason == null ? 0 : reason.hashCode) +
        isRecurring.hashCode +
        source_.hashCode +
        (holidayKey == null ? 0 : holidayKey.hashCode);

  factory ClosureDtoOutput.fromJson(Map<String, dynamic> json) => _$ClosureDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ClosureDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ClosureDtoOutputSource_Enum {
@JsonValue(r'manual')
manual(r'manual'),
@JsonValue(r'hebcal')
hebcal(r'hebcal'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ClosureDtoOutputSource_Enum(this.value);

final String value;

@override
String toString() => value;
}


