//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'send_message_dto_media_data.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendMessageDtoMediaData {
  /// Returns a new [SendMessageDtoMediaData] instance.
  SendMessageDtoMediaData({

    required  this.base64,

    required  this.filename,

    required  this.mimeType,
  });

  @JsonKey(
    
    name: r'base64',
    required: true,
    includeIfNull: false,
  )


  final String base64;



  @JsonKey(
    
    name: r'filename',
    required: true,
    includeIfNull: false,
  )


  final String filename;



  @JsonKey(
    
    name: r'mimeType',
    required: true,
    includeIfNull: false,
  )


  final String mimeType;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SendMessageDtoMediaData &&
      other.base64 == base64 &&
      other.filename == filename &&
      other.mimeType == mimeType;

    @override
    int get hashCode =>
        base64.hashCode +
        filename.hashCode +
        mimeType.hashCode;

  factory SendMessageDtoMediaData.fromJson(Map<String, dynamic> json) => _$SendMessageDtoMediaDataFromJson(json);

  Map<String, dynamic> toJson() => _$SendMessageDtoMediaDataToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

