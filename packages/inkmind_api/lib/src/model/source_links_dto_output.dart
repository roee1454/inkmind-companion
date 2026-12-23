//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/source_links_dto_output_links_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'source_links_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SourceLinksDtoOutput {
  /// Returns a new [SourceLinksDtoOutput] instance.
  SourceLinksDtoOutput({

    required  this.phone,

    required  this.links,
  });

  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: true,
  )


  final String? phone;



  @JsonKey(
    
    name: r'links',
    required: true,
    includeIfNull: false,
  )


  final List<SourceLinksDtoOutputLinksInner> links;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SourceLinksDtoOutput &&
      other.phone == phone &&
      other.links == links;

    @override
    int get hashCode =>
        (phone == null ? 0 : phone.hashCode) +
        links.hashCode;

  factory SourceLinksDtoOutput.fromJson(Map<String, dynamic> json) => _$SourceLinksDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$SourceLinksDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

