class_name PlannedActionCommand
extends RefCounted

enum ActionType { WAIT, FIRE_MAIN, FIRE_SECONDARY, LAND, REPAIR }

var unit_instance_id: int = GameConstants.INVALID_ID
var action_type: ActionType = ActionType.WAIT
var target_unit_id: int = GameConstants.INVALID_ID
var target_position: Vector2 = Vector2.ZERO

func to_dict() -> Dictionary:
    return {
        "unit_instance_id": unit_instance_id, "action_type": action_type,
        "target_unit_id": target_unit_id,
        "target_position": Serialize.vec2_to_dict(target_position),
    }

static func from_dict(data: Dictionary) -> PlannedActionCommand:
    var command: PlannedActionCommand = PlannedActionCommand.new()
    command.unit_instance_id = data.get("unit_instance_id", GameConstants.INVALID_ID)
    command.action_type = data.get("action_type", ActionType.WAIT)
    command.target_unit_id = data.get("target_unit_id", GameConstants.INVALID_ID)
    command.target_position = Serialize.vec2_from_dict(data.get("target_position", {}))
    return command
