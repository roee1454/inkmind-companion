//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'analytics_dto_output_stops_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsDtoOutputStopsInner {
  /// Returns a new [AnalyticsDtoOutputStopsInner] instance.
  AnalyticsDtoOutputStopsInner({

    required  this.stop,

    required  this.count,
  });

  @JsonKey(
    
    name: r'stop',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AnalyticsDtoOutputStopsInnerStopEnum.unknownDefaultOpenApi,
  )


  final AnalyticsDtoOutputStopsInnerStopEnum stop;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'count',
    required: true,
    includeIfNull: false,
  )


  final int count;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsDtoOutputStopsInner &&
      other.stop == stop &&
      other.count == count;

    @override
    int get hashCode =>
        stop.hashCode +
        count.hashCode;

  factory AnalyticsDtoOutputStopsInner.fromJson(Map<String, dynamic> json) => _$AnalyticsDtoOutputStopsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsDtoOutputStopsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum AnalyticsDtoOutputStopsInnerStopEnum {
@JsonValue(r'no_request')
noRequest(r'no_request'),
@JsonValue(r'choosing')
choosing(r'choosing'),
@JsonValue(r'details')
details(r'details'),
@JsonValue(r'choosing_slot')
choosingSlot(r'choosing_slot'),
@JsonValue(r'left_waiting')
leftWaiting(r'left_waiting'),
@JsonValue(r'hold')
hold(r'hold'),
@JsonValue(r'cancelled')
cancelled(r'cancelled'),
@JsonValue(r'waiting_studio')
waitingStudio(r'waiting_studio'),
@JsonValue(r'in_progress')
inProgress(r'in_progress'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AnalyticsDtoOutputStopsInnerStopEnum(this.value);

final String value;

@override
String toString() => value;
}


