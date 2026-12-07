class_name CollisionResolver
extends RefCounted

static func collect_damage(units: Array[UnitInstance]) -> Dictionary[int, int]:
    var result: Dictionary[int, int] = {}
    for unit: UnitInstance in units:
        result[unit.instance_id] = 0
    for i: int in range(units.size()):
        for j: int in range(i + 1, units.size()):
            var a: UnitInstance = units[i]
            var b: UnitInstance = units[j]
            var a_data: UnitData = a.get_data()
            var b_data: UnitData = b.get_data()
            if a_data == null or b_data == null:
                continue
            var limit: float = a_data.tactical_radius + b_data.tactical_radius + GameConstants.COLLISION_EPSILON
            if a.tactical_position.distance_to(b.tactical_position) <= limit:
                result[a.instance_id] += b.total_armor()
                result[b.instance_id] += a.total_armor()
    return result
