//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_cards_dto_output_cards_inner_reference_images_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardsDtoOutputCardsInnerReferenceImagesInner {
  /// Returns a new [BotCardsDtoOutputCardsInnerReferenceImagesInner] instance.
  BotCardsDtoOutputCardsInnerReferenceImagesInner({

    required  this.url,

    required  this.downloadUrl,

    required  this.name,
  });

  @JsonKey(
    
    name: r'url',
    required: true,
    includeIfNull: false,
  )


  final String url;



  @JsonKey(
    
    name: r'downloadUrl',
    required: true,
    includeIfNull: false,
  )


  final String downloadUrl;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardsDtoOutputCardsInnerReferenceImagesInner &&
      other.url == url &&
      other.downloadUrl == downloadUrl &&
      other.name == name;

    @override
    int get hashCode =>
        url.hashCode +
        downloadUrl.hashCode +
        name.hashCode;

  factory BotCardsDtoOutputCardsInnerReferenceImagesInner.fromJson(Map<String, dynamic> json) => _$BotCardsDtoOutputCardsInnerReferenceImagesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardsDtoOutputCardsInnerReferenceImagesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

