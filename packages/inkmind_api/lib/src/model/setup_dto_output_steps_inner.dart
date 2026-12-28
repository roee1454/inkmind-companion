//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'setup_dto_output_steps_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SetupDtoOutputStepsInner {
  /// Returns a new [SetupDtoOutputStepsInner] instance.
  SetupDtoOutputStepsInner({

    required  this.id,

    required  this.stage,

    required  this.done,

    required  this.dismissed,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  unknownEnumValue: SetupDtoOutputStepsInnerIdEnum.unknownDefaultOpenApi,
  )


  final SetupDtoOutputStepsInnerIdEnum id;



          // minimum: 1
          // maximum: 3
  @JsonKey(
    
    name: r'stage',
    required: true,
    includeIfNull: false,
  )


  final int stage;



  @JsonKey(
    
    name: r'done',
    required: true,
    includeIfNull: false,
  )


  final bool done;



  @JsonKey(
    
    name: r'dismissed',
    required: true,
    includeIfNull: false,
  )


  final bool dismissed;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SetupDtoOutputStepsInner &&
      other.id == id &&
      other.stage == stage &&
      other.done == done &&
      other.dismissed == dismissed;

    @override
    int get hashCode =>
        id.hashCode +
        stage.hashCode +
        done.hashCode +
        dismissed.hashCode;

  factory SetupDtoOutputStepsInner.fromJson(Map<String, dynamic> json) => _$SetupDtoOutputStepsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$SetupDtoOutputStepsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum SetupDtoOutputStepsInnerIdEnum {
@JsonValue(r'whatsapp')
whatsapp(r'whatsapp'),
@JsonValue(r'work_hours')
workHours(r'work_hours'),
@JsonValue(r'google_calendar')
googleCalendar(r'google_calendar'),
@JsonValue(r'payment')
payment(r'payment'),
@JsonValue(r'faq')
faq(r'faq'),
@JsonValue(r'health_form')
healthForm(r'health_form'),
@JsonValue(r'policies')
policies(r'policies'),
@JsonValue(r'closures')
closures(r'closures'),
@JsonValue(r'portfolio')
portfolio(r'portfolio'),
@JsonValue(r'past_chats')
pastChats(r'past_chats'),
@JsonValue(r'team')
team(r'team'),
@JsonValue(r'notifications')
notifications(r'notifications'),
@JsonValue(r'review_link')
reviewLink(r'review_link'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const SetupDtoOutputStepsInnerIdEnum(this.value);

final String value;

@override
String toString() => value;
}


