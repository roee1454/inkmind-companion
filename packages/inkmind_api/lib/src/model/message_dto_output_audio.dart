//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'message_dto_output_audio.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MessageDtoOutputAudio {
  /// Returns a new [MessageDtoOutputAudio] instance.
  MessageDtoOutputAudio({

    required  this.durationMs,

    required  this.waveform,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'durationMs',
    required: true,
    includeIfNull: false,
  )


  final int durationMs;



  @JsonKey(
    
    name: r'waveform',
    required: true,
    includeIfNull: false,
  )


  final List<int> waveform;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MessageDtoOutputAudio &&
      other.durationMs == durationMs &&
      other.waveform == waveform;

    @override
    int get hashCode =>
        durationMs.hashCode +
        waveform.hashCode;

  factory MessageDtoOutputAudio.fromJson(Map<String, dynamic> json) => _$MessageDtoOutputAudioFromJson(json);

  Map<String, dynamic> toJson() => _$MessageDtoOutputAudioToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

