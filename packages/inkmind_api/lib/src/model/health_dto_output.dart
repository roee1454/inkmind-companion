//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'health_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HealthDtoOutput {
  /// Returns a new [HealthDtoOutput] instance.
  HealthDtoOutput({

    required  this.status,

    required  this.database,

    required  this.time,
  });

  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: HealthDtoOutputStatusEnum.unknownDefaultOpenApi,
  )


  final HealthDtoOutputStatusEnum status;



  @JsonKey(
    
    name: r'database',
    required: true,
    includeIfNull: false,
  unknownEnumValue: HealthDtoOutputDatabaseEnum.unknownDefaultOpenApi,
  )


  final HealthDtoOutputDatabaseEnum database;



  @JsonKey(
    
    name: r'time',
    required: true,
    includeIfNull: false,
  )


  final DateTime time;





    @override
    bool operator ==(Object other) => identical(this, other) || other is HealthDtoOutput &&
      other.status == status &&
      other.database == database &&
      other.time == time;

    @override
    int get hashCode =>
        status.hashCode +
        database.hashCode +
        time.hashCode;

  factory HealthDtoOutput.fromJson(Map<String, dynamic> json) => _$HealthDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$HealthDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum HealthDtoOutputStatusEnum {
@JsonValue(r'ok')
ok(r'ok'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const HealthDtoOutputStatusEnum(this.value);

final String value;

@override
String toString() => value;
}



enum HealthDtoOutputDatabaseEnum {
@JsonValue(r'up')
up(r'up'),
@JsonValue(r'down')
down(r'down'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const HealthDtoOutputDatabaseEnum(this.value);

final String value;

@override
String toString() => value;
}


