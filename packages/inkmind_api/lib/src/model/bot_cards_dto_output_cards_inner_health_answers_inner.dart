//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_cards_dto_output_cards_inner_health_answers_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardsDtoOutputCardsInnerHealthAnswersInner {
  /// Returns a new [BotCardsDtoOutputCardsInnerHealthAnswersInner] instance.
  BotCardsDtoOutputCardsInnerHealthAnswersInner({

    required  this.question,

    required  this.answer,

    required  this.alert,
  });

  @JsonKey(
    
    name: r'question',
    required: true,
    includeIfNull: false,
  )


  final String question;



  @JsonKey(
    
    name: r'answer',
    required: true,
    includeIfNull: false,
  )


  final String answer;



  @JsonKey(
    
    name: r'alert',
    required: true,
    includeIfNull: false,
  )


  final bool alert;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardsDtoOutputCardsInnerHealthAnswersInner &&
      other.question == question &&
      other.answer == answer &&
      other.alert == alert;

    @override
    int get hashCode =>
        question.hashCode +
        answer.hashCode +
        alert.hashCode;

  factory BotCardsDtoOutputCardsInnerHealthAnswersInner.fromJson(Map<String, dynamic> json) => _$BotCardsDtoOutputCardsInnerHealthAnswersInnerFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardsDtoOutputCardsInnerHealthAnswersInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

