//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'problem_details_dto_errors_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProblemDetailsDtoErrorsInner {
  /// Returns a new [ProblemDetailsDtoErrorsInner] instance.
  ProblemDetailsDtoErrorsInner({

    required  this.path,

    required  this.message,
  });

  @JsonKey(
    
    name: r'path',
    required: true,
    includeIfNull: false,
  )


  final String path;



  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProblemDetailsDtoErrorsInner &&
      other.path == path &&
      other.message == message;

    @override
    int get hashCode =>
        path.hashCode +
        message.hashCode;

  factory ProblemDetailsDtoErrorsInner.fromJson(Map<String, dynamic> json) => _$ProblemDetailsDtoErrorsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ProblemDetailsDtoErrorsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

