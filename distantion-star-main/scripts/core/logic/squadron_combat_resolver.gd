class_name SquadronCombatResolver

static func resolve_squadron_damage(targets: Array, attackers: Array) -> void:
    var current_target_index = 0
    
    for weapon in attackers:
        if current_target_index >= targets.size():
            break
        
        var target = targets[current_target_index]
        var damage = weapon.calculate_damage()
        
        target.take_damage(damage)
        
        if target.is_dead():
            current_target_index += 1
