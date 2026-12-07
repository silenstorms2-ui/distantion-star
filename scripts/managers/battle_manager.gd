class_name BattleManager
extends Node

signal battle_started(battle_id: int)
signal battle_round_resolved(battle_id: int, round_number: int)
signal battle_finished(battle_id: int, result: int)

var game_state: GameState = null

func start_battle(system_id: int, planet_id: int, attacker_player_id: int, defender_player_id: int) -> BattleState:
    if game_state == null:
        Log.error("BattleManager: game_state не задан")
        return null
    var battle: BattleState = BattleState.new()
    battle.battle_id = game_state.allocate_id(&"battle")
    battle.system_id = system_id
    battle.planet_id = planet_id
    battle.attacker_player_id = attacker_player_id
    battle.defender_player_id = defender_player_id
    battle.phase = BattleState.BattlePhase.DEPLOY
    _deploy_units(battle)
    game_state.active_battles.append(battle)
    battle_started.emit(battle.battle_id)
    # TODO: генерация тактической карты и зон высадки по размеру системы
    return battle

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
    battle.phase = BattleState.BattlePhase.PLAN_MOVE
    battle_round_resolved.emit(battle.battle_id, battle.round_number)
    _check_outcome(battle)

func retreat(battle: BattleState) -> void:
    battle.result = BattleState.BattleResult.RETREAT
    _finish(battle)

func _deploy_units(battle: BattleState) -> void:
    # TODO: выгрузка сквадов атакующего и гарнизона защитника в боевые позиции
    pass

func _apply_movement(battle: BattleState) -> void:
    var sorted: Array[PlannedMoveCommand] = []
    sorted.assign(battle.move_commands)
    sorted.sort_custom(func(a: PlannedMoveCommand, b: PlannedMoveCommand) -> bool:
        return a.unit_instance_id < b.unit_instance_id)
    for command: PlannedMoveCommand in sorted:
        _move_unit(battle, command)
    battle.move_commands.clear()

func _move_unit(battle: BattleState, command: PlannedMoveCommand) -> void:
    var unit: UnitInstance = _find_unit(battle, command.unit_instance_id)
    if unit == null:
        return
    # TODO: ограничение дальностью хода, коллизии и блокировка движения (blocks_movement)
    unit.tactical_position = command.target_position

func _collect_weapon_damage(battle: BattleState) -> Dictionary[int, int]:
    var damage: Dictionary[int, int] = {}
    for unit: UnitInstance in battle.units:
        damage[unit.instance_id] = 0
    # TODO: порядок по instance_id, дальность и LoS, залпы через SquadCombatResolver
    return damage

func _remove_destroyed(battle: BattleState) -> void:
    var alive: Array[UnitInstance] = []
    for unit: UnitInstance in battle.units:
        if not unit.is_destroyed():
            alive.append(unit)
    battle.units = alive

func _check_outcome(battle: BattleState) -> void:
    var attackers_alive: int = _count_side(battle, battle.attacker_player_id)
    var defenders_alive: int = _count_side(battle, battle.defender_player_id)
    if attackers_alive == 0 and defenders_alive == 0:
        battle.result = BattleState.BattleResult.MUTUAL_LOSS
    elif attackers_alive == 0:
        battle.result = BattleState.BattleResult.DEFENDER_WIN
    elif defenders_alive == 0:
        battle.result = BattleState.BattleResult.ATTACKER_WIN
    else:
        return
    _finish(battle)

func _count_side(battle: BattleState, player_id: int) -> int:
    var total: int = 0
    for unit: UnitInstance in battle.units:
        if unit.owner_id == player_id:
            total += 1
    return total

func _finish(battle: BattleState) -> void:
    battle.phase = BattleState.BattlePhase.FINISHED
    if game_state != null:
        game_state.active_battles.erase(battle)
    battle_finished.emit(battle.battle_id, battle.result)
    # TODO: орбитальные турели/щиты, трофеи, опыт и захват планеты

func _find_unit(battle: BattleState, instance_id: int) -> UnitInstance:
    for unit: UnitInstance in battle.units:
        if unit.instance_id == instance_id:
            return unit
    return null
