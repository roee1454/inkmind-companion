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

    required  this.references,

    required  this.followUpAsked,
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
    
    name: r'references',
    required: true,
    includeIfNull: false,
  )


  final List<String> references;



  @JsonKey(
    
    name: r'followUpAsked',
    required: true,
    includeIfNull: false,
  )


  final bool followUpAsked;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardsDtoOutputCardsInnerDetails &&
      other.description == description &&
      other.placement == placement &&
      other.size == size &&
      other.references == references &&
      other.followUpAsked == followUpAsked;

    @override
    int get hashCode =>
        description.hashCode +
        placement.hashCode +
        (size == null ? 0 : size.hashCode) +
        references.hashCode +
        followUpAsked.hashCode;

  factory BotCardsDtoOutputCardsInnerDetails.fromJson(Map<String, dynamic> json) => _$BotCardsDtoOutputCardsInnerDetailsFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardsDtoOutputCardsInnerDetailsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

