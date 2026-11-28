//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'pipeline_dto_output_leads_without_project_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PipelineDtoOutputLeadsWithoutProjectInner {
  /// Returns a new [PipelineDtoOutputLeadsWithoutProjectInner] instance.
  PipelineDtoOutputLeadsWithoutProjectInner({

    required  this.customerId,

    required  this.name,

    required  this.phone,

    required  this.source_,

    required  this.conversationId,

    required  this.updatedAt,
  });

  @JsonKey(
    
    name: r'customerId',
    required: true,
    includeIfNull: false,
  )


  final String customerId;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: true,
  )


  final String? source_;



  @JsonKey(
    
    name: r'conversationId',
    required: true,
    includeIfNull: true,
  )


  final String? conversationId;



  @JsonKey(
    
    name: r'updatedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime updatedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PipelineDtoOutputLeadsWithoutProjectInner &&
      other.customerId == customerId &&
      other.name == name &&
      other.phone == phone &&
      other.source_ == source_ &&
      other.conversationId == conversationId &&
      other.updatedAt == updatedAt;

    @override
    int get hashCode =>
        customerId.hashCode +
        (name == null ? 0 : name.hashCode) +
        phone.hashCode +
        (source_ == null ? 0 : source_.hashCode) +
        (conversationId == null ? 0 : conversationId.hashCode) +
        updatedAt.hashCode;

  factory PipelineDtoOutputLeadsWithoutProjectInner.fromJson(Map<String, dynamic> json) => _$PipelineDtoOutputLeadsWithoutProjectInnerFromJson(json);

  Map<String, dynamic> toJson() => _$PipelineDtoOutputLeadsWithoutProjectInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

