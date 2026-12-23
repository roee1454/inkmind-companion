//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_cards_dto_output_cards_inner_customer_blacklist.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardsDtoOutputCardsInnerCustomerBlacklist {
  /// Returns a new [BotCardsDtoOutputCardsInnerCustomerBlacklist] instance.
  BotCardsDtoOutputCardsInnerCustomerBlacklist({

    required  this.reason,

    required  this.note,
  });

  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnum.unknownDefaultOpenApi,
  )


  final BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnum reason;



  @JsonKey(
    
    name: r'note',
    required: true,
    includeIfNull: true,
  )


  final String? note;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardsDtoOutputCardsInnerCustomerBlacklist &&
      other.reason == reason &&
      other.note == note;

    @override
    int get hashCode =>
        reason.hashCode +
        (note == null ? 0 : note.hashCode);

  factory BotCardsDtoOutputCardsInnerCustomerBlacklist.fromJson(Map<String, dynamic> json) => _$BotCardsDtoOutputCardsInnerCustomerBlacklistFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardsDtoOutputCardsInnerCustomerBlacklistToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnum {
@JsonValue(r'no_show')
noShow(r'no_show'),
@JsonValue(r'abusive')
abusive(r'abusive'),
@JsonValue(r'unpleasant')
unpleasant(r'unpleasant'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardsDtoOutputCardsInnerCustomerBlacklistReasonEnum(this.value);

final String value;

@override
String toString() => value;
}


