class_name GameManager
extends Node

signal mode_changed(mode: int)

enum GameMode { MAIN_MENU, GALAXY_MAP, SYSTEM_MAP, COLONY, TACTICAL_BATTLE }

var game_state: GameState = null
var current_mode: GameMode = GameMode.MAIN_MENU

@onready var turn_manager: TurnManager = $TurnManager
@onready var economy_manager: EconomyManager = $EconomyManager
@onready var construction_manager: ConstructionManager = $ConstructionManager
@onready var fleet_manager: FleetManager = $FleetManager
@onready var battle_manager: BattleManager = $BattleManager
@onready var save_manager: SaveManager = $SaveManager
@onready var ai_manager: AiManager = $AiManager

func new_game(seed_value: int, system_count: int = 10, richness: float = 1.0) -> void:
    game_state = GameState.new()
    game_state.rng_seed = seed_value
    GalaxyGenerator.generate(game_state, system_count, richness)
    turn_manager.game_state = game_state
    save_manager.game_state = game_state
    # TODO: стартовые колонии и флоты игрока и AI
    Log.info("Новая игра: систем %d" % game_state.galaxy.systems.size())

func change_mode(mode: GameMode) -> void:
    current_mode = mode
    mode_changed.emit(mode)