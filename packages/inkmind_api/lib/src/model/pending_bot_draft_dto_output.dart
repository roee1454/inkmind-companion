//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/pending_bot_draft_dto_output_draft.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pending_bot_draft_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PendingBotDraftDtoOutput {
  /// Returns a new [PendingBotDraftDtoOutput] instance.
  PendingBotDraftDtoOutput({

    required  this.draft,
  });

  @JsonKey(
    
    name: r'draft',
    required: true,
    includeIfNull: true,
  )


  final PendingBotDraftDtoOutputDraft? draft;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PendingBotDraftDtoOutput &&
      other.draft == draft;

    @override
    int get hashCode =>
        (draft == null ? 0 : draft.hashCode);

  factory PendingBotDraftDtoOutput.fromJson(Map<String, dynamic> json) => _$PendingBotDraftDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$PendingBotDraftDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

