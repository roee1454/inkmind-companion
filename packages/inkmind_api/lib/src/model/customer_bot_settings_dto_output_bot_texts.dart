//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'customer_bot_settings_dto_output_bot_texts.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerBotSettingsDtoOutputBotTexts {
  /// Returns a new [CustomerBotSettingsDtoOutputBotTexts] instance.
  CustomerBotSettingsDtoOutputBotTexts({

    required  this.slotConfirmation,

    required  this.depositNotice,

    required  this.healthFormRequest,

    required  this.paymentDetails,

    required  this.bookingConfirmed,

    required  this.holdReminder,

    required  this.holdExpired,

    required  this.appointmentReminder,

    required  this.studioCancelled,

    required  this.staffHoldAck,

     this.arrivalInfo,

     this.tattooPreparation,
  });

  @JsonKey(
    
    name: r'slotConfirmation',
    required: true,
    includeIfNull: false,
  )


  final String slotConfirmation;



  @JsonKey(
    
    name: r'depositNotice',
    required: true,
    includeIfNull: false,
  )


  final String depositNotice;



  @JsonKey(
    
    name: r'healthFormRequest',
    required: true,
    includeIfNull: false,
  )


  final String healthFormRequest;



  @JsonKey(
    
    name: r'paymentDetails',
    required: true,
    includeIfNull: false,
  )


  final String paymentDetails;



  @JsonKey(
    
    name: r'bookingConfirmed',
    required: true,
    includeIfNull: false,
  )


  final String bookingConfirmed;



  @JsonKey(
    
    name: r'holdReminder',
    required: true,
    includeIfNull: false,
  )


  final String holdReminder;



  @JsonKey(
    
    name: r'holdExpired',
    required: true,
    includeIfNull: false,
  )


  final String holdExpired;



  @JsonKey(
    
    name: r'appointmentReminder',
    required: true,
    includeIfNull: false,
  )


  final String appointmentReminder;



  @JsonKey(
    
    name: r'studioCancelled',
    required: true,
    includeIfNull: false,
  )


  final String studioCancelled;



  @JsonKey(
    
    name: r'staffHoldAck',
    required: true,
    includeIfNull: false,
  )


  final String staffHoldAck;



          // absent from a server older than this client
  @JsonKey(
    
    name: r'arrivalInfo',
    required: false,
    includeIfNull: false,
  )


  final String? arrivalInfo;



          // absent from a server older than this client
  @JsonKey(
    
    name: r'tattooPreparation',
    required: false,
    includeIfNull: false,
  )


  final String? tattooPreparation;




    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerBotSettingsDtoOutputBotTexts &&
      other.slotConfirmation == slotConfirmation &&
      other.depositNotice == depositNotice &&
      other.healthFormRequest == healthFormRequest &&
      other.paymentDetails == paymentDetails &&
      other.bookingConfirmed == bookingConfirmed &&
      other.holdReminder == holdReminder &&
      other.holdExpired == holdExpired &&
      other.appointmentReminder == appointmentReminder &&
      other.studioCancelled == studioCancelled &&
      other.staffHoldAck == staffHoldAck &&
      other.arrivalInfo == arrivalInfo &&
      other.tattooPreparation == tattooPreparation;

    @override
    int get hashCode =>
        slotConfirmation.hashCode +
        depositNotice.hashCode +
        healthFormRequest.hashCode +
        paymentDetails.hashCode +
        bookingConfirmed.hashCode +
        holdReminder.hashCode +
        holdExpired.hashCode +
        appointmentReminder.hashCode +
        studioCancelled.hashCode +
        staffHoldAck.hashCode +
        (arrivalInfo == null ? 0 : arrivalInfo.hashCode) +
        (tattooPreparation == null ? 0 : tattooPreparation.hashCode);

  factory CustomerBotSettingsDtoOutputBotTexts.fromJson(Map<String, dynamic> json) => _$CustomerBotSettingsDtoOutputBotTextsFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerBotSettingsDtoOutputBotTextsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

