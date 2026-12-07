class_name GalaxyMapUi
extends Control

signal system_selected(system_id: int)
signal end_turn_requested

var game_state: GameState = null

@onready var turn_label: Label = $TopBar/TurnLabel
@onready var system_list: ItemList = $Panels/SystemList
@onready var end_turn_button: Button = $TopBar/EndTurnButton

func _ready() -> void:
    end_turn_button.pressed.connect(_on_end_turn_pressed)
    system_list.item_selected.connect(_on_system_item_selected)
    GameManager.turn_finished.connect(_on_turn_finished)

func bind(state: GameState) -> void:
    game_state = state
    _refresh()

func _refresh() -> void:
    if game_state == null:
        return
    turn_label.text = "Ход %d" % game_state.turn_number
    system_list.clear()
    var ids: Array[int] = game_state.galaxy.systems.keys()
    ids.sort()
    for system_id: int in ids:
        system_list.add_item("Система #%d" % system_id)

func _on_end_turn_pressed() -> void:
    end_turn_requested.emit()
    # TODO: GameManager.turn_manager.process_turn()
    _refresh()

func _on_system_item_selected(index: int) -> void:
    var system_id: int = index + 1
    system_selected.emit(system_id)
    # TODO: переход в режим SYSTEM_MAP и открытие scenes/system_map.tscn

func _on_turn_finished(turn_number: int) -> void:
    if turn_label != null:
        turn_label.text = "Ход %d" % turn_number
