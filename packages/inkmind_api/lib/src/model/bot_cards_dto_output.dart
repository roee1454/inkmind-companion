//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'bot_cards_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardsDtoOutput {
  /// Returns a new [BotCardsDtoOutput] instance.
  BotCardsDtoOutput({

    required  this.cards,
  });

  @JsonKey(
    
    name: r'cards',
    required: true,
    includeIfNull: false,
  )


  final List<BotCardsDtoOutputCardsInner> cards;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardsDtoOutput &&
      other.cards == cards;

    @override
    int get hashCode =>
        cards.hashCode;

  factory BotCardsDtoOutput.fromJson(Map<String, dynamic> json) => _$BotCardsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

