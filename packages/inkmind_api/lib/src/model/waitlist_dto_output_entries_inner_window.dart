//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'waitlist_dto_output_entries_inner_window.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WaitlistDtoOutputEntriesInnerWindow {
  /// Returns a new [WaitlistDtoOutputEntriesInnerWindow] instance.
  WaitlistDtoOutputEntriesInnerWindow({

    required  this.days,

    required  this.from,

    required  this.to,
  });

  @JsonKey(
    
    name: r'days',
    required: true,
    includeIfNull: false,
  )


  final List<int> days;



  @JsonKey(
    
    name: r'from',
    required: true,
    includeIfNull: false,
  )


  final String from;



  @JsonKey(
    
    name: r'to',
    required: true,
    includeIfNull: false,
  )


  final String to;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WaitlistDtoOutputEntriesInnerWindow &&
      other.days == days &&
      other.from == from &&
      other.to == to;

    @override
    int get hashCode =>
        days.hashCode +
        from.hashCode +
        to.hashCode;

  factory WaitlistDtoOutputEntriesInnerWindow.fromJson(Map<String, dynamic> json) => _$WaitlistDtoOutputEntriesInnerWindowFromJson(json);

  Map<String, dynamic> toJson() => _$WaitlistDtoOutputEntriesInnerWindowToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

