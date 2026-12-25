//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_cards_dto_output_cards_inner_estimate.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardsDtoOutputCardsInnerEstimate {
  /// Returns a new [BotCardsDtoOutputCardsInnerEstimate] instance.
  BotCardsDtoOutputCardsInnerEstimate({

    required  this.durationMinutes,

    required  this.priceMin,

    required  this.priceMax,

    required  this.deposit,
  });

  @JsonKey(
    
    name: r'durationMinutes',
    required: true,
    includeIfNull: false,
  )


  final int durationMinutes;



  @JsonKey(
    
    name: r'priceMin',
    required: true,
    includeIfNull: true,
  )


  final int? priceMin;



  @JsonKey(
    
    name: r'priceMax',
    required: true,
    includeIfNull: true,
  )


  final int? priceMax;



  @JsonKey(
    
    name: r'deposit',
    required: true,
    includeIfNull: false,
  )


  final int deposit;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardsDtoOutputCardsInnerEstimate &&
      other.durationMinutes == durationMinutes &&
      other.priceMin == priceMin &&
      other.priceMax == priceMax &&
      other.deposit == deposit;

    @override
    int get hashCode =>
        durationMinutes.hashCode +
        (priceMin == null ? 0 : priceMin.hashCode) +
        (priceMax == null ? 0 : priceMax.hashCode) +
        deposit.hashCode;

  factory BotCardsDtoOutputCardsInnerEstimate.fromJson(Map<String, dynamic> json) => _$BotCardsDtoOutputCardsInnerEstimateFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardsDtoOutputCardsInnerEstimateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

