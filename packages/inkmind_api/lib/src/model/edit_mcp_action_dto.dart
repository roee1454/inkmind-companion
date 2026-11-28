//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'edit_mcp_action_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EditMcpActionDto {
  /// Returns a new [EditMcpActionDto] instance.
  EditMcpActionDto({

    required  this.editing,

     this.args,
  });

  @JsonKey(
    
    name: r'editing',
    required: true,
    includeIfNull: false,
  )


  final bool editing;



  @JsonKey(
    
    name: r'args',
    required: false,
    includeIfNull: false,
  )


  final Map<String, Object>? args;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EditMcpActionDto &&
      other.editing == editing &&
      other.args == args;

    @override
    int get hashCode =>
        editing.hashCode +
        args.hashCode;

  factory EditMcpActionDto.fromJson(Map<String, dynamic> json) => _$EditMcpActionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$EditMcpActionDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

