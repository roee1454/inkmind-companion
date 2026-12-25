// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_bot_settings_dto_output_bot_texts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerBotSettingsDtoOutputBotTexts
_$CustomerBotSettingsDtoOutputBotTextsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerBotSettingsDtoOutputBotTexts', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'slotConfirmation',
      'depositNotice',
      'healthFormRequest',
      'paymentDetails',
      'bookingConfirmed',
      'holdReminder',
      'holdExpired',
      'appointmentReminder',
      'studioCancelled',
      'staffHoldAck',
    ],
  );
  final val = CustomerBotSettingsDtoOutputBotTexts(
    slotConfirmation: $checkedConvert('slotConfirmation', (v) => v as String),
    depositNotice: $checkedConvert('depositNotice', (v) => v as String),
    healthFormRequest: $checkedConvert('healthFormRequest', (v) => v as String),
    paymentDetails: $checkedConvert('paymentDetails', (v) => v as String),
    bookingConfirmed: $checkedConvert('bookingConfirmed', (v) => v as String),
    holdReminder: $checkedConvert('holdReminder', (v) => v as String),
    holdExpired: $checkedConvert('holdExpired', (v) => v as String),
    appointmentReminder: $checkedConvert(
      'appointmentReminder',
      (v) => v as String,
    ),
    studioCancelled: $checkedConvert('studioCancelled', (v) => v as String),
    staffHoldAck: $checkedConvert('staffHoldAck', (v) => v as String),
    arrivalInfo: $checkedConvert('arrivalInfo', (v) => v as String?),
    tattooPreparation: $checkedConvert(
      'tattooPreparation',
      (v) => v as String?,
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerBotSettingsDtoOutputBotTextsToJson(
  CustomerBotSettingsDtoOutputBotTexts instance,
) => <String, dynamic>{
  'slotConfirmation': instance.slotConfirmation,
  'depositNotice': instance.depositNotice,
  'healthFormRequest': instance.healthFormRequest,
  'paymentDetails': instance.paymentDetails,
  'bookingConfirmed': instance.bookingConfirmed,
  'holdReminder': instance.holdReminder,
  'holdExpired': instance.holdExpired,
  'appointmentReminder': instance.appointmentReminder,
  'studioCancelled': instance.studioCancelled,
  'staffHoldAck': instance.staffHoldAck,
  'arrivalInfo': ?instance.arrivalInfo,
  'tattooPreparation': ?instance.tattooPreparation,
};
