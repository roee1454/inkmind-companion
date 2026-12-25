//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_customer_bot_settings_dto_bot_texts.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateCustomerBotSettingsDtoBotTexts {
  /// Returns a new [UpdateCustomerBotSettingsDtoBotTexts] instance.
  UpdateCustomerBotSettingsDtoBotTexts({

     this.slotConfirmation,

     this.depositNotice,

     this.healthFormRequest,

     this.paymentDetails,

     this.bookingConfirmed,

     this.holdReminder,

     this.holdExpired,

     this.appointmentReminder,

     this.studioCancelled,

     this.staffHoldAck,

     this.arrivalInfo,

     this.tattooPreparation,
  });

  @JsonKey(
    
    name: r'slotConfirmation',
    required: false,
    includeIfNull: false,
  )


  final String? slotConfirmation;



  @JsonKey(
    
    name: r'depositNotice',
    required: false,
    includeIfNull: false,
  )


  final String? depositNotice;



  @JsonKey(
    
    name: r'healthFormRequest',
    required: false,
    includeIfNull: false,
  )


  final String? healthFormRequest;



  @JsonKey(
    
    name: r'paymentDetails',
    required: false,
    includeIfNull: false,
  )


  final String? paymentDetails;



  @JsonKey(
    
    name: r'bookingConfirmed',
    required: false,
    includeIfNull: false,
  )


  final String? bookingConfirmed;



  @JsonKey(
    
    name: r'holdReminder',
    required: false,
    includeIfNull: false,
  )


  final String? holdReminder;



  @JsonKey(
    
    name: r'holdExpired',
    required: false,
    includeIfNull: false,
  )


  final String? holdExpired;



  @JsonKey(
    
    name: r'appointmentReminder',
    required: false,
    includeIfNull: false,
  )


  final String? appointmentReminder;



  @JsonKey(
    
    name: r'studioCancelled',
    required: false,
    includeIfNull: false,
  )


  final String? studioCancelled;



  @JsonKey(
    
    name: r'staffHoldAck',
    required: false,
    includeIfNull: false,
  )


  final String? staffHoldAck;



  @JsonKey(
    
    name: r'arrivalInfo',
    required: false,
    includeIfNull: false,
  )


  final String? arrivalInfo;



  @JsonKey(
    
    name: r'tattooPreparation',
    required: false,
    includeIfNull: false,
  )


  final String? tattooPreparation;




    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateCustomerBotSettingsDtoBotTexts &&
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

  factory UpdateCustomerBotSettingsDtoBotTexts.fromJson(Map<String, dynamic> json) => _$UpdateCustomerBotSettingsDtoBotTextsFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateCustomerBotSettingsDtoBotTextsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

