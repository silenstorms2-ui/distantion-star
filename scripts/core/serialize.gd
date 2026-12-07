class_name Serialize
extends RefCounted

static func vec2_to_dict(value: Vector2) -> Dictionary:
    return {"x": value.x, "y": value.y}

static func vec2_from_dict(data: Dictionary) -> Vector2:
    return Vector2(float(data.get("x", 0.0)), float(data.get("y", 0.0)))

static func to_id_array(source: Dictionary) -> Array:
    var keys: Array = source.keys()
    keys.sort()
    var result: Array = []
    for key: int in keys:
        result.append({"id": key, "value": source[key].to_dict()})
    return result
