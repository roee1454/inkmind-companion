//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_customer_bot_settings_dto_bot_active_hours_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateCustomerBotSettingsDtoBotActiveHoursInner {
  /// Returns a new [UpdateCustomerBotSettingsDtoBotActiveHoursInner] instance.
  UpdateCustomerBotSettingsDtoBotActiveHoursInner({

    required  this.day,

    required  this.start,

    required  this.end,
  });

          // minimum: 0
          // maximum: 6
  @JsonKey(
    
    name: r'day',
    required: true,
    includeIfNull: false,
  )


  final int day;



  @JsonKey(
    
    name: r'start',
    required: true,
    includeIfNull: false,
  )


  final String start;



  @JsonKey(
    
    name: r'end',
    required: true,
    includeIfNull: false,
  )


  final String end;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateCustomerBotSettingsDtoBotActiveHoursInner &&
      other.day == day &&
      other.start == start &&
      other.end == end;

    @override
    int get hashCode =>
        day.hashCode +
        start.hashCode +
        end.hashCode;

  factory UpdateCustomerBotSettingsDtoBotActiveHoursInner.fromJson(Map<String, dynamic> json) => _$UpdateCustomerBotSettingsDtoBotActiveHoursInnerFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateCustomerBotSettingsDtoBotActiveHoursInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

