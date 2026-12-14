//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'pending_bot_draft_dto_output_draft.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PendingBotDraftDtoOutputDraft {
  /// Returns a new [PendingBotDraftDtoOutputDraft] instance.
  PendingBotDraftDtoOutputDraft({

    required  this.turnId,

    required  this.text,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'turnId',
    required: true,
    includeIfNull: false,
  )


  final String turnId;



  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PendingBotDraftDtoOutputDraft &&
      other.turnId == turnId &&
      other.text == text &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        turnId.hashCode +
        text.hashCode +
        createdAt.hashCode;

  factory PendingBotDraftDtoOutputDraft.fromJson(Map<String, dynamic> json) => _$PendingBotDraftDtoOutputDraftFromJson(json);

  Map<String, dynamic> toJson() => _$PendingBotDraftDtoOutputDraftToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

