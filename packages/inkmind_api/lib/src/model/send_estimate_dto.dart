//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'send_estimate_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendEstimateDto {
  /// Returns a new [SendEstimateDto] instance.
  SendEstimateDto({

    required  this.priceMin,

    required  this.priceMax,

    required  this.durationMinutes,

     this.sessions = 1,

    required  this.deposit,
  });

          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'priceMin',
    required: true,
    includeIfNull: false,
  )


  final int priceMin;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'priceMax',
    required: true,
    includeIfNull: false,
  )


  final int priceMax;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'durationMinutes',
    required: true,
    includeIfNull: false,
  )


  final int durationMinutes;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'sessions',
    defaultValue: 1,
    required: false,
    includeIfNull: false,
  )


  final int? sessions;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'deposit',
    required: true,
    includeIfNull: false,
  )


  final int deposit;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SendEstimateDto &&
      other.priceMin == priceMin &&
      other.priceMax == priceMax &&
      other.durationMinutes == durationMinutes &&
      other.sessions == sessions &&
      other.deposit == deposit;

    @override
    int get hashCode =>
        priceMin.hashCode +
        priceMax.hashCode +
        durationMinutes.hashCode +
        sessions.hashCode +
        deposit.hashCode;

  factory SendEstimateDto.fromJson(Map<String, dynamic> json) => _$SendEstimateDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SendEstimateDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

