class_name SquadCombatResolver
extends RefCounted

# Overkill не переносится: каждое орудие бьёт по первому живому члену сквада.
static func resolve_volley(members: Array[UnitInstance], damages: Array[int]) -> void:
    var index: int = 0
    for damage: int in damages:
        while index < members.size() and members[index].is_destroyed():
            index += 1
        if index >= members.size():
            return
        members[index].take_damage(damage)
