//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'analytics_dto_output_period.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsDtoOutputPeriod {
  /// Returns a new [AnalyticsDtoOutputPeriod] instance.
  AnalyticsDtoOutputPeriod({

    required  this.from,

    required  this.to,

    required  this.days,
  });

  @JsonKey(
    
    name: r'from',
    required: true,
    includeIfNull: false,
  )


  final DateTime from;



  @JsonKey(
    
    name: r'to',
    required: true,
    includeIfNull: false,
  )


  final DateTime to;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'days',
    required: true,
    includeIfNull: false,
  )


  final int days;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsDtoOutputPeriod &&
      other.from == from &&
      other.to == to &&
      other.days == days;

    @override
    int get hashCode =>
        from.hashCode +
        to.hashCode +
        days.hashCode;

  factory AnalyticsDtoOutputPeriod.fromJson(Map<String, dynamic> json) => _$AnalyticsDtoOutputPeriodFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsDtoOutputPeriodToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

