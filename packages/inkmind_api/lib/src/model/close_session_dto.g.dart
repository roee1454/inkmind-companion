// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'close_session_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CloseSessionDto _$CloseSessionDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CloseSessionDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'finalPrice',
          'chargeWaived',
          'payments',
          'completesProject',
        ],
      );
      final val = CloseSessionDto(
        finalPrice: $checkedConvert('finalPrice', (v) => (v as num?)?.toInt()),
        chargeWaived: $checkedConvert('chargeWaived', (v) => v as bool),
        payments: $checkedConvert(
          'payments',
          (v) => (v as List<dynamic>)
              .map(
                (e) => CloseSessionDtoPaymentsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        note: $checkedConvert('note', (v) => v as String?),
        completesProject: $checkedConvert('completesProject', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$CloseSessionDtoToJson(CloseSessionDto instance) =>
    <String, dynamic>{
      'finalPrice': instance.finalPrice,
      'chargeWaived': instance.chargeWaived,
      'payments': instance.payments.map((e) => e.toJson()).toList(),
      'note': ?instance.note,
      'completesProject': instance.completesProject,
    };
