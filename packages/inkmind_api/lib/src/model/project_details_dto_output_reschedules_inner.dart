//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'project_details_dto_output_reschedules_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectDetailsDtoOutputReschedulesInner {
  /// Returns a new [ProjectDetailsDtoOutputReschedulesInner] instance.
  ProjectDetailsDtoOutputReschedulesInner({

    required  this.appointmentId,

    required  this.fromStart,

    required  this.toStart,

    required  this.actor,

    required  this.at,
  });

  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'fromStart',
    required: true,
    includeIfNull: false,
  )


  final String fromStart;



  @JsonKey(
    
    name: r'toStart',
    required: true,
    includeIfNull: false,
  )


  final String toStart;



  @JsonKey(
    
    name: r'actor',
    required: true,
    includeIfNull: false,
  )


  final String actor;



  @JsonKey(
    
    name: r'at',
    required: true,
    includeIfNull: false,
  )


  final DateTime at;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectDetailsDtoOutputReschedulesInner &&
      other.appointmentId == appointmentId &&
      other.fromStart == fromStart &&
      other.toStart == toStart &&
      other.actor == actor &&
      other.at == at;

    @override
    int get hashCode =>
        appointmentId.hashCode +
        fromStart.hashCode +
        toStart.hashCode +
        actor.hashCode +
        at.hashCode;

  factory ProjectDetailsDtoOutputReschedulesInner.fromJson(Map<String, dynamic> json) => _$ProjectDetailsDtoOutputReschedulesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectDetailsDtoOutputReschedulesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

