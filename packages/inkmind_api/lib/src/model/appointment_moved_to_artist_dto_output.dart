//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/appointment_moved_to_artist_dto_output_appointment.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_moved_to_artist_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentMovedToArtistDtoOutput {
  /// Returns a new [AppointmentMovedToArtistDtoOutput] instance.
  AppointmentMovedToArtistDtoOutput({

    required  this.appointment,

    required  this.projectMoved,

    required  this.customerTold,
  });

  @JsonKey(
    
    name: r'appointment',
    required: true,
    includeIfNull: false,
  )


  final AppointmentMovedToArtistDtoOutputAppointment appointment;



  @JsonKey(
    
    name: r'projectMoved',
    required: true,
    includeIfNull: false,
  )


  final bool projectMoved;



  @JsonKey(
    
    name: r'customerTold',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AppointmentMovedToArtistDtoOutputCustomerToldEnum.unknownDefaultOpenApi,
  )


  final AppointmentMovedToArtistDtoOutputCustomerToldEnum customerTold;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentMovedToArtistDtoOutput &&
      other.appointment == appointment &&
      other.projectMoved == projectMoved &&
      other.customerTold == customerTold;

    @override
    int get hashCode =>
        appointment.hashCode +
        projectMoved.hashCode +
        customerTold.hashCode;

  factory AppointmentMovedToArtistDtoOutput.fromJson(Map<String, dynamic> json) => _$AppointmentMovedToArtistDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentMovedToArtistDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum AppointmentMovedToArtistDtoOutputCustomerToldEnum {
@JsonValue(r'sent')
sent(r'sent'),
@JsonValue(r'not_asked')
notAsked(r'not_asked'),
@JsonValue(r'window_closed')
windowClosed(r'window_closed'),
@JsonValue(r'no_conversation')
noConversation(r'no_conversation'),
@JsonValue(r'blocked')
blocked(r'blocked'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AppointmentMovedToArtistDtoOutputCustomerToldEnum(this.value);

final String value;

@override
String toString() => value;
}


