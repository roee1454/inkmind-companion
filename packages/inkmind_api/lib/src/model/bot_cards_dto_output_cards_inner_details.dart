//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_cards_dto_output_cards_inner_details.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardsDtoOutputCardsInnerDetails {
  /// Returns a new [BotCardsDtoOutputCardsInnerDetails] instance.
  BotCardsDtoOutputCardsInnerDetails({

     this.description,

     this.placement,

     this.size,

     this.style,

    required  this.references,

     this.bigPiece,

    required  this.followUpAsked,

     this.slotText,

     this.insistEstimate,

     this.declinedArtists,
  });

  @JsonKey(
    
    name: r'description',
    required: false,
    includeIfNull: false,
  )


  final String? description;



  @JsonKey(
    
    name: r'placement',
    required: false,
    includeIfNull: false,
  )


  final String? placement;



  @JsonKey(
    
    name: r'size',
    required: false,
    includeIfNull: false,
  )


  final Object? size;



  @JsonKey(
    
    name: r'style',
    required: false,
    includeIfNull: false,
  unknownEnumValue: BotCardsDtoOutputCardsInnerDetailsStyleEnum.unknownDefaultOpenApi,
  )


  final BotCardsDtoOutputCardsInnerDetailsStyleEnum? style;



  @JsonKey(
    
    name: r'references',
    required: true,
    includeIfNull: false,
  )


  final List<String> references;



  @JsonKey(
    
    name: r'bigPiece',
    required: false,
    includeIfNull: false,
  )


  final bool? bigPiece;



  @JsonKey(
    
    name: r'followUpAsked',
    required: true,
    includeIfNull: false,
  )


  final bool followUpAsked;



  @JsonKey(
    
    name: r'slotText',
    required: false,
    includeIfNull: false,
  )


  final String? slotText;



  @JsonKey(
    
    name: r'insistEstimate',
    required: false,
    includeIfNull: false,
  )


  final bool? insistEstimate;



  @JsonKey(
    
    name: r'declinedArtists',
    required: false,
    includeIfNull: false,
  )


  final List<String>? declinedArtists;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardsDtoOutputCardsInnerDetails &&
      other.description == description &&
      other.placement == placement &&
      other.size == size &&
      other.style == style &&
      other.references == references &&
      other.bigPiece == bigPiece &&
      other.followUpAsked == followUpAsked &&
      other.slotText == slotText &&
      other.insistEstimate == insistEstimate &&
      other.declinedArtists == declinedArtists;

    @override
    int get hashCode =>
        description.hashCode +
        placement.hashCode +
        (size == null ? 0 : size.hashCode) +
        style.hashCode +
        references.hashCode +
        bigPiece.hashCode +
        followUpAsked.hashCode +
        slotText.hashCode +
        insistEstimate.hashCode +
        declinedArtists.hashCode;

  factory BotCardsDtoOutputCardsInnerDetails.fromJson(Map<String, dynamic> json) => _$BotCardsDtoOutputCardsInnerDetailsFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardsDtoOutputCardsInnerDetailsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardsDtoOutputCardsInnerDetailsStyleEnum {
@JsonValue(r'fine_line')
fineLine(r'fine_line'),
@JsonValue(r'lettering')
lettering(r'lettering'),
@JsonValue(r'realism')
realism(r'realism'),
@JsonValue(r'traditional')
traditional(r'traditional'),
@JsonValue(r'blackwork')
blackwork(r'blackwork'),
@JsonValue(r'geometric')
geometric(r'geometric'),
@JsonValue(r'watercolor')
watercolor(r'watercolor'),
@JsonValue(r'anime')
anime(r'anime'),
@JsonValue(r'japanese')
japanese(r'japanese'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardsDtoOutputCardsInnerDetailsStyleEnum(this.value);

final String value;

@override
String toString() => value;
}


