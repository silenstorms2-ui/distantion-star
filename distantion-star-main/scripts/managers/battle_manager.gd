class_name BattleManager
extends Node

var game_state: GameState = null

signal battle_commands_changed(battle_id: int)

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

func confirm_deploy(battle: BattleState) -> void:
    if battle == null or battle.phase != BattleState.BattlePhase.DEPLOY:
        return
    battle.phase = BattleState.BattlePhase.PLAN_MOVE
    battle_commands_changed.emit(battle.battle_id)

func request_move(battle: BattleState, instance_id: int, player_id: int, target: Vector2) -> bool:
    var unit: UnitInstance = _validate_command(battle, instance_id, player_id)
    if unit == null:
        return false
    var data: UnitData = unit.get_data()
    if data == null or data.is_immobile:
        return false
    var clamped: Vector2 = Vector2(
        clampf(target.x, 0.0, GameConstants.TACTICAL_FIELD_SIZE),
        clampf(target.y, 0.0, GameConstants.TACTICAL_FIELD_SIZE))
    if unit.tactical_position.distance_to(clamped) > data.tactical_movement_range:
        Log.warn("Приказ движения отклонён: юнит %d вне дальности хода" % instance_id)
        return false
    # TODO: препятствия, blocks_movement и коллизии при движении (AI_CONTEXT §6.1)
    var existing: PlannedMoveCommand = _find_move_command(battle, instance_id)
    if existing == null:
        existing = PlannedMoveCommand.new()
        existing.unit_instance_id = instance_id
        battle.move_commands.append(existing)
    existing.target_position = clamped
    battle_commands_changed.emit(battle.battle_id)
    return true

func request_action(battle: BattleState, instance_id: int, player_id: int,
        action_type: PlannedActionCommand.ActionType, target_unit_id: int) -> bool:
    var unit: UnitInstance = _validate_command(battle, instance_id, player_id)
    if unit == null:
        return false
    var command: PlannedActionCommand = PlannedActionCommand.new()
    command.unit_instance_id = instance_id
    command.action_type = action_type
    command.target_unit_id = target_unit_id
    battle.action_commands.append(command)
    battle_commands_changed.emit(battle.battle_id)
    return true

func request_resolve_round(battle: BattleState) -> void:
    if battle == null or not _is_planning(battle):
        return
    resolve_round(battle)

func request_retreat(battle: BattleState, player_id: int) -> bool:
    if battle == null or not _is_planning(battle) or player_id != battle.attacker_player_id:
        return false
    # TODO: запрет отступления в радиусе поражения и у планеты с турелями (AI_CONTEXT §6.8)
    retreat(battle)
    return true

func _validate_command(battle: BattleState, instance_id: int, player_id: int) -> UnitInstance:
    if battle == null or not _is_planning(battle):
        return null
    var unit: UnitInstance = _find_unit(battle, instance_id)
    if unit == null or unit.owner_id != player_id or unit.is_destroyed():
        return null
    return unit

func _is_planning(battle: BattleState) -> bool:
    return battle.phase == BattleState.BattlePhase.PLAN_MOVE \
        or battle.phase == BattleState.BattlePhase.PLAN_ACTION

func _find_move_command(battle: BattleState, instance_id: int) -> PlannedMoveCommand:
    for command: PlannedMoveCommand in battle.move_commands:
        if command.unit_instance_id == instance_id:
            return command
    return null