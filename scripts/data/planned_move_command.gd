class_name PlannedMoveCommand
extends RefCounted

var unit_instance_id: int = GameConstants.INVALID_ID
var target_position: Vector2 = Vector2.ZERO

func to_dict() -> Dictionary:
    return {
        "unit_instance_id": unit_instance_id,
        "target_position": Serialize.vec2_to_dict(target_position),
    }

static func from_dict(data: Dictionary) -> PlannedMoveCommand:
    var command: PlannedMoveCommand = PlannedMoveCommand.new()
    command.unit_instance_id = data.get("unit_instance_id", GameConstants.INVALID_ID)
    command.target_position = Serialize.vec2_from_dict(data.get("target_position", {}))
    return command
