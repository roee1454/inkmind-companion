// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_customer_bot_settings_dto_bot_texts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateCustomerBotSettingsDtoBotTexts
_$UpdateCustomerBotSettingsDtoBotTextsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateCustomerBotSettingsDtoBotTexts', json, (
  $checkedConvert,
) {
  final val = UpdateCustomerBotSettingsDtoBotTexts(
    slotConfirmation: $checkedConvert('slotConfirmation', (v) => v as String?),
    depositNotice: $checkedConvert('depositNotice', (v) => v as String?),
    healthFormRequest: $checkedConvert(
      'healthFormRequest',
      (v) => v as String?,
    ),
    paymentDetails: $checkedConvert('paymentDetails', (v) => v as String?),
    bookingConfirmed: $checkedConvert('bookingConfirmed', (v) => v as String?),
    holdReminder: $checkedConvert('holdReminder', (v) => v as String?),
    holdExpired: $checkedConvert('holdExpired', (v) => v as String?),
    appointmentReminder: $checkedConvert(
      'appointmentReminder',
      (v) => v as String?,
    ),
    studioCancelled: $checkedConvert('studioCancelled', (v) => v as String?),
    staffHoldAck: $checkedConvert('staffHoldAck', (v) => v as String?),
    arrivalInfo: $checkedConvert('arrivalInfo', (v) => v as String?),
    tattooPreparation: $checkedConvert(
      'tattooPreparation',
      (v) => v as String?,
    ),
  );
  return val;
});

Map<String, dynamic> _$UpdateCustomerBotSettingsDtoBotTextsToJson(
  UpdateCustomerBotSettingsDtoBotTexts instance,
) => <String, dynamic>{
  'slotConfirmation': ?instance.slotConfirmation,
  'depositNotice': ?instance.depositNotice,
  'healthFormRequest': ?instance.healthFormRequest,
  'paymentDetails': ?instance.paymentDetails,
  'bookingConfirmed': ?instance.bookingConfirmed,
  'holdReminder': ?instance.holdReminder,
  'holdExpired': ?instance.holdExpired,
  'appointmentReminder': ?instance.appointmentReminder,
  'studioCancelled': ?instance.studioCancelled,
  'staffHoldAck': ?instance.staffHoldAck,
  'arrivalInfo': ?instance.arrivalInfo,
  'tattooPreparation': ?instance.tattooPreparation,
};
