//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'confirm_cancellation_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConfirmCancellationDto {
  /// Returns a new [ConfirmCancellationDto] instance.
  ConfirmCancellationDto({

     this.appointmentId,
  });

  @JsonKey(
    
    name: r'appointmentId',
    required: false,
    includeIfNull: false,
  )


  final String? appointmentId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConfirmCancellationDto &&
      other.appointmentId == appointmentId;

    @override
    int get hashCode =>
        appointmentId.hashCode;

  factory ConfirmCancellationDto.fromJson(Map<String, dynamic> json) => _$ConfirmCancellationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ConfirmCancellationDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

