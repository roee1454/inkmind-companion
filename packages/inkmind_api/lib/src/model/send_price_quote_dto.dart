//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'send_price_quote_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendPriceQuoteDto {
  /// Returns a new [SendPriceQuoteDto] instance.
  SendPriceQuoteDto({

    required  this.priceMinIls,

    required  this.priceMaxIls,

    required  this.depositAmount,

     this.durationMinutes,

     this.date,

     this.timeSlot,

     this.estimatedSessions,
  });

          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'priceMinIls',
    required: true,
    includeIfNull: false,
  )


  final int priceMinIls;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'priceMaxIls',
    required: true,
    includeIfNull: false,
  )


  final int priceMaxIls;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'depositAmount',
    required: true,
    includeIfNull: false,
  )


  final int depositAmount;



          // minimum: 15
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'durationMinutes',
    required: false,
    includeIfNull: false,
  )


  final int? durationMinutes;



  @JsonKey(
    
    name: r'date',
    required: false,
    includeIfNull: false,
  )


  final String? date;



  @JsonKey(
    
    name: r'timeSlot',
    required: false,
    includeIfNull: false,
  )


  final String? timeSlot;



          // minimum: 1
          // maximum: 50
  @JsonKey(
    
    name: r'estimatedSessions',
    required: false,
    includeIfNull: false,
  )


  final int? estimatedSessions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SendPriceQuoteDto &&
      other.priceMinIls == priceMinIls &&
      other.priceMaxIls == priceMaxIls &&
      other.depositAmount == depositAmount &&
      other.durationMinutes == durationMinutes &&
      other.date == date &&
      other.timeSlot == timeSlot &&
      other.estimatedSessions == estimatedSessions;

    @override
    int get hashCode =>
        priceMinIls.hashCode +
        priceMaxIls.hashCode +
        depositAmount.hashCode +
        durationMinutes.hashCode +
        date.hashCode +
        timeSlot.hashCode +
        (estimatedSessions == null ? 0 : estimatedSessions.hashCode);

  factory SendPriceQuoteDto.fromJson(Map<String, dynamic> json) => _$SendPriceQuoteDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SendPriceQuoteDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

