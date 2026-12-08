class_name BattleState
extends RefCounted

enum BattlePhase { DEPLOY, PLAN_MOVE, PLAN_ACTION, RESOLVE, FINISHED }
enum BattleResult { NONE, ATTACKER_WIN, DEFENDER_WIN, MUTUAL_LOSS, RETREAT }

var battle_id: int = GameConstants.INVALID_ID
var system_id: int = GameConstants.INVALID_ID
var planet_id: int = GameConstants.INVALID_ID
var attacker_player_id: int = GameConstants.INVALID_ID
var defender_player_id: int = GameConstants.INVALID_ID
var round_number: int = 0
var phase: BattlePhase = BattlePhase.DEPLOY
var result: BattleResult = BattleResult.NONE
var units: Array[UnitInstance] = []
var move_commands: Array[PlannedMoveCommand] = []
var action_commands: Array[PlannedActionCommand] = []

func to_dict() -> Dictionary:
    return {
        "battle_id": battle_id, "system_id": system_id, "planet_id": planet_id,
        "attacker_player_id": attacker_player_id, "defender_player_id": defender_player_id,
        "round_number": round_number, "phase": phase, "result": result,
        "units": units.map(func(u: UnitInstance) -> Dictionary: return u.to_dict()),
        "move_commands": move_commands.map(func(c: PlannedMoveCommand) -> Dictionary: return c.to_dict()),
        "action_commands": action_commands.map(func(c: PlannedActionCommand) -> Dictionary: return c.to_dict()),
    }

static func from_dict(data: Dictionary) -> BattleState:
    var battle: BattleState = BattleState.new()
    battle.battle_id = data.get("battle_id", GameConstants.INVALID_ID)
    battle.system_id = data.get("system_id", GameConstants.INVALID_ID)
    battle.planet_id = data.get("planet_id", GameConstants.INVALID_ID)
    battle.attacker_player_id = data.get("attacker_player_id", GameConstants.INVALID_ID)
    battle.defender_player_id = data.get("defender_player_id", GameConstants.INVALID_ID)
    battle.round_number = data.get("round_number", 0)
    battle.phase = data.get("phase", BattlePhase.DEPLOY)
    battle.result = data.get("result", BattleResult.NONE)
    for raw: Dictionary in data.get("units", []):
        battle.units.append(UnitInstance.from_dict(raw))
    for raw: Dictionary in data.get("move_commands", []):
        battle.move_commands.append(PlannedMoveCommand.from_dict(raw))
    for raw: Dictionary in data.get("action_commands", []):
        battle.action_commands.append(PlannedActionCommand.from_dict(raw))
    return battle
