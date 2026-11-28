// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'confirm_cancellation_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConfirmCancellationDto _$ConfirmCancellationDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ConfirmCancellationDto', json, ($checkedConvert) {
  final val = ConfirmCancellationDto(
    appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ConfirmCancellationDtoToJson(
  ConfirmCancellationDto instance,
) => <String, dynamic>{'appointmentId': ?instance.appointmentId};
