//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/appointment_summary_result_dto_output_summary.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_summary_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentSummaryResultDtoOutput {
  /// Returns a new [AppointmentSummaryResultDtoOutput] instance.
  AppointmentSummaryResultDtoOutput({

    required  this.summary,
  });

  @JsonKey(
    
    name: r'summary',
    required: true,
    includeIfNull: true,
  )


  final AppointmentSummaryResultDtoOutputSummary? summary;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentSummaryResultDtoOutput &&
      other.summary == summary;

    @override
    int get hashCode =>
        (summary == null ? 0 : summary.hashCode);

  factory AppointmentSummaryResultDtoOutput.fromJson(Map<String, dynamic> json) => _$AppointmentSummaryResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentSummaryResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

