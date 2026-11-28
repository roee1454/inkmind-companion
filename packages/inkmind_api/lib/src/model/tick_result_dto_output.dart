//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'tick_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TickResultDtoOutput {
  /// Returns a new [TickResultDtoOutput] instance.
  TickResultDtoOutput({

    required  this.reminders3d,

    required  this.reminders1d,

    required  this.healingChecks,

    required  this.stalledNudges,

    required  this.projectFeedback,

    required  this.consultationFollowups,

    required  this.projectsLost,

    required  this.pastCompleted,

    required  this.stalePendingCancelled,

    required  this.staffDigest,

    required  this.reconciled,

    required  this.total,

     this.plan,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'reminders3d',
    required: true,
    includeIfNull: false,
  )


  final int reminders3d;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'reminders1d',
    required: true,
    includeIfNull: false,
  )


  final int reminders1d;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'healingChecks',
    required: true,
    includeIfNull: false,
  )


  final int healingChecks;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'stalledNudges',
    required: true,
    includeIfNull: false,
  )


  final int stalledNudges;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'projectFeedback',
    required: true,
    includeIfNull: false,
  )


  final int projectFeedback;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'consultationFollowups',
    required: true,
    includeIfNull: false,
  )


  final int consultationFollowups;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'projectsLost',
    required: true,
    includeIfNull: false,
  )


  final int projectsLost;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'pastCompleted',
    required: true,
    includeIfNull: false,
  )


  final int pastCompleted;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'stalePendingCancelled',
    required: true,
    includeIfNull: false,
  )


  final int stalePendingCancelled;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'staffDigest',
    required: true,
    includeIfNull: false,
  )


  final int staffDigest;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'reconciled',
    required: true,
    includeIfNull: false,
  )


  final int reconciled;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final int total;



  @JsonKey(
    
    name: r'plan',
    required: false,
    includeIfNull: false,
  )


  final List<Map<String, Object>>? plan;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TickResultDtoOutput &&
      other.reminders3d == reminders3d &&
      other.reminders1d == reminders1d &&
      other.healingChecks == healingChecks &&
      other.stalledNudges == stalledNudges &&
      other.projectFeedback == projectFeedback &&
      other.consultationFollowups == consultationFollowups &&
      other.projectsLost == projectsLost &&
      other.pastCompleted == pastCompleted &&
      other.stalePendingCancelled == stalePendingCancelled &&
      other.staffDigest == staffDigest &&
      other.reconciled == reconciled &&
      other.total == total &&
      other.plan == plan;

    @override
    int get hashCode =>
        reminders3d.hashCode +
        reminders1d.hashCode +
        healingChecks.hashCode +
        stalledNudges.hashCode +
        projectFeedback.hashCode +
        consultationFollowups.hashCode +
        projectsLost.hashCode +
        pastCompleted.hashCode +
        stalePendingCancelled.hashCode +
        staffDigest.hashCode +
        reconciled.hashCode +
        total.hashCode +
        plan.hashCode;

  factory TickResultDtoOutput.fromJson(Map<String, dynamic> json) => _$TickResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$TickResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

