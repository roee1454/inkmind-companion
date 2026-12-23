//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'source_links_dto_output_links_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SourceLinksDtoOutputLinksInner {
  /// Returns a new [SourceLinksDtoOutputLinksInner] instance.
  SourceLinksDtoOutputLinksInner({

    required  this.source_,

    required  this.text,

    required  this.url,
  });

  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: false,
  unknownEnumValue: SourceLinksDtoOutputLinksInnerSource_Enum.unknownDefaultOpenApi,
  )


  final SourceLinksDtoOutputLinksInnerSource_Enum source_;



  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;



  @JsonKey(
    
    name: r'url',
    required: true,
    includeIfNull: true,
  )


  final String? url;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SourceLinksDtoOutputLinksInner &&
      other.source_ == source_ &&
      other.text == text &&
      other.url == url;

    @override
    int get hashCode =>
        source_.hashCode +
        text.hashCode +
        (url == null ? 0 : url.hashCode);

  factory SourceLinksDtoOutputLinksInner.fromJson(Map<String, dynamic> json) => _$SourceLinksDtoOutputLinksInnerFromJson(json);

  Map<String, dynamic> toJson() => _$SourceLinksDtoOutputLinksInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum SourceLinksDtoOutputLinksInnerSource_Enum {
@JsonValue(r'instagram')
instagram(r'instagram'),
@JsonValue(r'tiktok')
tiktok(r'tiktok'),
@JsonValue(r'facebook')
facebook(r'facebook'),
@JsonValue(r'google')
google(r'google'),
@JsonValue(r'website')
website(r'website'),
@JsonValue(r'referral')
referral(r'referral'),
@JsonValue(r'walk-in')
walkIn(r'walk-in'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown')
unknown(r'unknown'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const SourceLinksDtoOutputLinksInnerSource_Enum(this.value);

final String value;

@override
String toString() => value;
}


