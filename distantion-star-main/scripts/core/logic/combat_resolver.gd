class_name CombatResolver
extends RefCounted

static func calculate_damage(attacker: UnitData, target: UnitData, base_damage: int) -> int:
    var modifier: float = 1.0
    match target.get_armor_class():
        UnitData.ArmorClass.LIGHT:
            modifier = attacker.damage_multiplier_vs_light_armor
        UnitData.ArmorClass.MEDIUM:
            modifier = attacker.damage_multiplier_vs_medium_armor
        UnitData.ArmorClass.HEAVY:
            modifier = attacker.damage_multiplier_vs_heavy_armor
    return maxi(0, floori(float(base_damage) * modifier))

static func regenerate_shield(unit: UnitInstance) -> void:
    var data: UnitData = unit.get_data()
    if data == null or unit.shield_broken_this_round:
        unit.shield_broken_this_round = false
        return
    var regen: int = floori(float(data.shield_max) * data.shield_regen_percent) + data.shield_regen_flat
    unit.current_shield = mini(data.shield_max, unit.current_shield + regen)
