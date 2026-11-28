//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/close_session_dto_payments_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'close_session_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CloseSessionDto {
  /// Returns a new [CloseSessionDto] instance.
  CloseSessionDto({

    required  this.finalPrice,

    required  this.chargeWaived,

    required  this.payments,

     this.note,

    required  this.completesProject,
  });

          // maximum: 1000000
  @JsonKey(
    
    name: r'finalPrice',
    required: true,
    includeIfNull: true,
  )


  final int? finalPrice;



  @JsonKey(
    
    name: r'chargeWaived',
    required: true,
    includeIfNull: false,
  )


  final bool chargeWaived;



  @JsonKey(
    
    name: r'payments',
    required: true,
    includeIfNull: false,
  )


  final List<CloseSessionDtoPaymentsInner> payments;



  @JsonKey(
    
    name: r'note',
    required: false,
    includeIfNull: false,
  )


  final String? note;



  @JsonKey(
    
    name: r'completesProject',
    required: true,
    includeIfNull: false,
  )


  final bool completesProject;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CloseSessionDto &&
      other.finalPrice == finalPrice &&
      other.chargeWaived == chargeWaived &&
      other.payments == payments &&
      other.note == note &&
      other.completesProject == completesProject;

    @override
    int get hashCode =>
        (finalPrice == null ? 0 : finalPrice.hashCode) +
        chargeWaived.hashCode +
        payments.hashCode +
        note.hashCode +
        completesProject.hashCode;

  factory CloseSessionDto.fromJson(Map<String, dynamic> json) => _$CloseSessionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CloseSessionDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

