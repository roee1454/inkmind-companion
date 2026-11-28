//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/notification_list_dto_output_items_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_list_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationListDtoOutput {
  /// Returns a new [NotificationListDtoOutput] instance.
  NotificationListDtoOutput({

    required  this.items,

    required  this.nextCursor,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<NotificationListDtoOutputItemsInner> items;



  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationListDtoOutput &&
      other.items == items &&
      other.nextCursor == nextCursor;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode);

  factory NotificationListDtoOutput.fromJson(Map<String, dynamic> json) => _$NotificationListDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationListDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

