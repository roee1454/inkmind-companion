//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/project_details_dto_output_files_inspiration_inner_payment.dart';
import 'package:json_annotation/json_annotation.dart';

part 'project_details_dto_output_files_inspiration_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectDetailsDtoOutputFilesInspirationInner {
  /// Returns a new [ProjectDetailsDtoOutputFilesInspirationInner] instance.
  ProjectDetailsDtoOutputFilesInspirationInner({

    required  this.url,

    required  this.downloadUrl,

    required  this.name,

    required  this.mime,

    required  this.width,

    required  this.height,

    required  this.receivedAt,

    required  this.payment,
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



  @JsonKey(
    
    name: r'mime',
    required: true,
    includeIfNull: true,
  )


  final String? mime;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'width',
    required: true,
    includeIfNull: true,
  )


  final int? width;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'height',
    required: true,
    includeIfNull: true,
  )


  final int? height;



  @JsonKey(
    
    name: r'receivedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? receivedAt;



  @JsonKey(
    
    name: r'payment',
    required: true,
    includeIfNull: true,
  )


  final ProjectDetailsDtoOutputFilesInspirationInnerPayment? payment;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectDetailsDtoOutputFilesInspirationInner &&
      other.url == url &&
      other.downloadUrl == downloadUrl &&
      other.name == name &&
      other.mime == mime &&
      other.width == width &&
      other.height == height &&
      other.receivedAt == receivedAt &&
      other.payment == payment;

    @override
    int get hashCode =>
        url.hashCode +
        downloadUrl.hashCode +
        name.hashCode +
        (mime == null ? 0 : mime.hashCode) +
        (width == null ? 0 : width.hashCode) +
        (height == null ? 0 : height.hashCode) +
        (receivedAt == null ? 0 : receivedAt.hashCode) +
        (payment == null ? 0 : payment.hashCode);

  factory ProjectDetailsDtoOutputFilesInspirationInner.fromJson(Map<String, dynamic> json) => _$ProjectDetailsDtoOutputFilesInspirationInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectDetailsDtoOutputFilesInspirationInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

