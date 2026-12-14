//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/waitlist_dto_output_entries_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'waitlist_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WaitlistDtoOutput {
  /// Returns a new [WaitlistDtoOutput] instance.
  WaitlistDtoOutput({

    required  this.entries,
  });

  @JsonKey(
    
    name: r'entries',
    required: true,
    includeIfNull: false,
  )


  final List<WaitlistDtoOutputEntriesInner> entries;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WaitlistDtoOutput &&
      other.entries == entries;

    @override
    int get hashCode =>
        entries.hashCode;

  factory WaitlistDtoOutput.fromJson(Map<String, dynamic> json) => _$WaitlistDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$WaitlistDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

