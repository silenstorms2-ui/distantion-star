class_name BattleManager
extends Node

var game_state: GameState = null

func resolve_round(battle: BattleState) -> void:
    battle.phase = BattleState.BattlePhase.RESOLVE
    _apply_movement(battle)
    var damage: Dictionary[int, int] = _collect_weapon_damage(battle)
    var collisions: Dictionary[int, int] = CollisionResolver.collect_damage(battle.units)
    for unit_id: int in collisions:
        damage[unit_id] = damage.get(unit_id, 0) + collisions[unit_id]
    for unit: UnitInstance in battle.units:
        unit.take_damage(damage.get(unit.instance_id, 0))
    _remove_destroyed(battle)
    for unit: UnitInstance in battle.units:
        CombatResolver.regenerate_shield(unit)
    battle.round_number += 1
    # TODO: проверка исхода, отступление атакующего, орбитальные турели и щит

func _apply_movement(battle: BattleState) -> void:
    pass # TODO: применение PlannedMoveCommand по возрастанию instance_id

func _collect_weapon_damage(battle: BattleState) -> Dictionary[int, int]:
    var damage: Dictionary[int, int] = {}
    # TODO: дальность, LoS, сквады, порядок по instance_id
    return damage

func _remove_destroyed(battle: BattleState) -> void:
    var alive: Array[UnitInstance] = []
    for unit: UnitInstance in battle.units:
        if not unit.is_destroyed():
            alive.append(unit)
    battle.units = alive