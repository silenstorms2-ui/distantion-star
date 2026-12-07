class_name BattleScreen
extends Control

signal close_requested

var battle: BattleState = null
var manager: BattleManager = null
var local_player_id: int = GameConstants.INVALID_ID
var selected_unit_id: int = GameConstants.INVALID_ID

var _round_label: Label = null
var _phase_label: Label = null
var _hint: Label = null
var _deploy_button: Button = null
var _resolve_button: Button = null
var _retreat_button: Button = null
var _field: BattleFieldView = null
var _panel: UnitInfoPanel = null

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _build_layout()

func bind(target_battle: BattleState, target_manager: BattleManager, player_id: int) -> void:
    battle = target_battle
    manager = target_manager
    local_player_id = player_id
    _field.bind(battle)
    manager.battle_round_resolved.connect(_on_round_resolved)
    manager.battle_finished.connect(_on_battle_finished)
    manager.battle_commands_changed.connect(_on_commands_changed)
    _field.unit_clicked.connect(_on_unit_clicked)
    _field.move_requested.connect(_on_move_requested)
    _deploy_button.pressed.connect(_on_deploy_pressed)
    _resolve_button.pressed.connect(_on_resolve_pressed)
    _retreat_button.pressed.connect(_on_retreat_pressed)
    _refresh()

func _unhandled_key_input(event: InputEvent) -> void:
    if battle == null or not (event is InputEventKey):
        return
    var key: InputEventKey = event as InputEventKey
    if not key.pressed or key.echo:
        return
    if key.keycode == KEY_TAB:
        _select_next_own_unit()
        get_viewport().set_input_as_handled()
    elif key.keycode == KEY_SPACE:
        _on_resolve_pressed()
        get_viewport().set_input_as_handled()

func _build_layout() -> void:
    var margin: MarginContainer = MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for side: String in ["left", "top", "right", "bottom"]:
        margin.add_theme_constant_override("margin_" + side, 12)
    add_child(margin)
    var column: VBoxContainer = VBoxContainer.new()
    column.add_theme_constant_override("separation", 8)
    margin.add_child(column)
    column.add_child(_build_hud())
    var body: HBoxContainer = HBoxContainer.new()
    body.add_theme_constant_override("separation", 8)
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    column.add_child(body)
    _field = BattleFieldView.new()
    _field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _field.size_flags_vertical = Control.SIZE_EXPAND_FILL
    body.add_child(_field)
    _panel = UnitInfoPanel.new()
    body.add_child(_panel)
    _hint = _make_hint()
    column.add_child(_hint)

func _build_hud() -> Control:
    var panel: PanelContainer = PanelContainer.new()
    panel.add_theme_stylebox_override("panel", BattleUiStyle.panel())
    var row: HBoxContainer = HBoxContainer.new()
    row.add_theme_constant_override("separation", 12)
    panel.add_child(row)
    _round_label = Label.new()
    _round_label.add_theme_font_size_override("font_size", BattleUiStyle.FONT_TITLE)
    _phase_label = Label.new()
    _phase_label.add_theme_color_override("font_color", BattleUiStyle.COLOR_TEXT_DIM)
    var spacer: Control = Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _deploy_button = Button.new()
    _deploy_button.text = "Начать бой"
    _resolve_button = Button.new()
    _resolve_button.text = "Разрешить раунд"
    _retreat_button = Button.new()
    _retreat_button.text = "Отступить"
    for node: Node in [_round_label, _phase_label, spacer, _deploy_button, _resolve_button, _retreat_button]:
        row.add_child(node)
    return panel

func _make_hint() -> Label:
    var label: Label = Label.new()
    label.add_theme_font_size_override("font_size", BattleUiStyle.FONT_SMALL)
    label.add_theme_color_override("font_color", BattleUiStyle.COLOR_TEXT_DIM)
    label.text = "ЛКМ — выбор · ПКМ — приказ движения · Tab — следующий свой юнит · Space — разрешить раунд"
    return label

func _refresh() -> void:
    if battle == null:
        return
    _round_label.text = "Раунд %d" % battle.round_number
    _phase_label.text = _phase_text(battle.phase)
    var planning: bool = battle.phase == BattleState.BattlePhase.PLAN_MOVE \
        or battle.phase == BattleState.BattlePhase.PLAN_ACTION
    _deploy_button.visible = battle.phase == BattleState.BattlePhase.DEPLOY
    _resolve_button.disabled = not planning
    _retreat_button.disabled = not planning or local_player_id != battle.attacker_player_id
    _field.refresh()
    _panel.refresh()

func _phase_text(phase: BattleState.BattlePhase) -> String:
    match phase:
        BattleState.BattlePhase.DEPLOY: return "Расстановка"
        BattleState.BattlePhase.PLAN_MOVE: return "Планирование движения"
        BattleState.BattlePhase.PLAN_ACTION: return "Планирование действий"
        BattleState.BattlePhase.RESOLVE: return "Разрешение"
        _: return "Бой завершён"

func _on_unit_clicked(instance_id: int) -> void:
    selected_unit_id = instance_id
    _field.set_selected(instance_id)
    var unit: UnitInstance = _find_unit(instance_id)
    if unit == null:
        _panel.clear()
    else:
        _panel.bind(unit)

func _on_move_requested(instance_id: int, target_position: Vector2) -> void:
    if not manager.request_move(battle, instance_id, local_player_id, target_position):
        _hint.text = "Приказ отклонён: проверьте дальность хода и принадлежность юнита"

func _on_deploy_pressed() -> void:
    manager.confirm_deploy(battle)

func _on_resolve_pressed() -> void:
    manager.request_resolve_round(battle)

func _on_retreat_pressed() -> void:
    manager.request_retreat(battle, local_player_id)

func _on_commands_changed(battle_id: int) -> void:
    if battle != null and battle_id == battle.battle_id:
        _refresh()

func _on_round_resolved(battle_id: int, _round_number: int) -> void:
    if battle == null or battle_id != battle.battle_id:
        return
    if _find_unit(selected_unit_id) == null:
        _on_unit_clicked(GameConstants.INVALID_ID)
    _refresh()

func _on_battle_finished(battle_id: int, result: int) -> void:
    if battle != null and battle_id == battle.battle_id:
        Log.info("Бой %d завершён, результат %d" % [battle_id, result])
        close_requested.emit()

func _select_next_own_unit() -> void:
    var own: Array[UnitInstance] = []
    for unit: UnitInstance in battle.units:
        if unit.owner_id == local_player_id and not unit.is_destroyed():
            own.append(unit)
    own.sort_custom(func(a: UnitInstance, b: UnitInstance) -> bool: return a.instance_id < b.instance_id)
    if own.is_empty():
        return
    var index: int = 0
    for i: int in range(own.size()):
        if own[i].instance_id == selected_unit_id:
            index = (i + 1) % own.size()
            break
    _on_unit_clicked(own[index].instance_id)

func _find_unit(instance_id: int) -> UnitInstance:
    if instance_id == GameConstants.INVALID_ID:
        return null
    for unit: UnitInstance in battle.units:
        if unit.instance_id == instance_id:
            return unit
    return null