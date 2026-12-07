class_name BattleFieldView
extends Control

signal unit_clicked(instance_id: int)
signal move_requested(instance_id: int, target_position: Vector2)

const FRAME_MARGIN: float = 10.0
const MIN_PICK_RADIUS: float = 0.45
const MIN_UNIT_PIXELS: float = 6.0

var battle: BattleState = null
var selected_unit_id: int = GameConstants.INVALID_ID

var _px_per_unit: float = 1.0
var _origin: Vector2 = Vector2.ZERO

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    resized.connect(queue_redraw)

func bind(target_battle: BattleState) -> void:
    battle = target_battle
    selected_unit_id = GameConstants.INVALID_ID
    queue_redraw()

func set_selected(instance_id: int) -> void:
    selected_unit_id = instance_id
    queue_redraw()

func refresh() -> void:
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if battle == null or not (event is InputEventMouseButton):
        return
    var mouse: InputEventMouseButton = event as InputEventMouseButton
    if not mouse.pressed:
        return
    _update_metrics()
    var world: Vector2 = _screen_to_world(mouse.position)
    if mouse.button_index == MOUSE_BUTTON_LEFT:
        unit_clicked.emit(_pick_unit(world))
        accept_event()
    elif mouse.button_index == MOUSE_BUTTON_RIGHT and selected_unit_id != GameConstants.INVALID_ID:
        move_requested.emit(selected_unit_id, world)
        accept_event()

func _draw() -> void:
    _update_metrics()
    draw_rect(Rect2(Vector2.ZERO, size), BattleUiStyle.COLOR_BG)
    if battle == null:
        return
    var field_rect: Rect2 = _field_rect()
    _draw_frame(field_rect)
    _draw_grid(field_rect)
    _draw_deploy_zones(field_rect)
    _draw_move_commands()
    _draw_units()
    _draw_selected_ranges()

func _update_metrics() -> void:
    var usable: Vector2 = size - Vector2.ONE * FRAME_MARGIN * 2.0
    var side: float = maxf(1.0, minf(usable.x, usable.y))
    _px_per_unit = side / GameConstants.TACTICAL_FIELD_SIZE
    var field_side: float = GameConstants.TACTICAL_FIELD_SIZE * _px_per_unit
    _origin = (size - Vector2.ONE * field_side) * 0.5

func _field_rect() -> Rect2:
    var side: float = GameConstants.TACTICAL_FIELD_SIZE * _px_per_unit
    return Rect2(_origin, Vector2.ONE * side)

func _world_to_screen(point: Vector2) -> Vector2:
    return _origin + point * _px_per_unit

func _screen_to_world(point: Vector2) -> Vector2:
    return (point - _origin) / _px_per_unit

func _draw_frame(rect: Rect2) -> void:
    draw_rect(rect, BattleUiStyle.COLOR_FIELD)
    draw_rect(rect.grow(4.0), BattleUiStyle.COLOR_FRAME, false, 3.0)
    draw_rect(rect, BattleUiStyle.COLOR_FRAME, false, 1.0)

func _draw_grid(rect: Rect2) -> void:
    var steps: int = int(GameConstants.TACTICAL_FIELD_SIZE)
    for i: int in range(1, steps):
        var offset: float = float(i) * _px_per_unit
        draw_line(rect.position + Vector2(offset, 0.0),
            rect.position + Vector2(offset, rect.size.y), BattleUiStyle.COLOR_GRID, 1.0)
        draw_line(rect.position + Vector2(0.0, offset),
            rect.position + Vector2(rect.size.x, offset), BattleUiStyle.COLOR_GRID, 1.0)

func _draw_deploy_zones(rect: Rect2) -> void:
    var zone: float = GameConstants.TACTICAL_DEPLOY_ZONE_WIDTH * _px_per_unit
    var left: Rect2 = Rect2(rect.position, Vector2(zone, rect.size.y))
    var right: Rect2 = Rect2(rect.position + Vector2(rect.size.x - zone, 0.0), Vector2(zone, rect.size.y))
    draw_rect(left, Color(BattleUiStyle.COLOR_ATTACKER, 0.07))
    draw_rect(right, Color(BattleUiStyle.COLOR_DEFENDER, 0.07))

func _draw_move_commands() -> void:
    var sorted: Array[PlannedMoveCommand] = []
    sorted.assign(battle.move_commands)
    sorted.sort_custom(func(a: PlannedMoveCommand, b: PlannedMoveCommand) -> bool:
        return a.unit_instance_id < b.unit_instance_id)
    for command: PlannedMoveCommand in sorted:
        var unit: UnitInstance = _find_unit(command.unit_instance_id)
        if unit == null:
            continue
        var from: Vector2 = _world_to_screen(unit.tactical_position)
        var to: Vector2 = _world_to_screen(command.target_position)
        var color: Color = BattleUiStyle.owner_color(battle, unit.owner_id)
        draw_line(from, to, Color(color, 0.6), 2.0, true)
        draw_circle(to, 4.0, Color(color, 0.8))

func _draw_units() -> void:
    var sorted: Array[UnitInstance] = []
    sorted.assign(battle.units)
    sorted.sort_custom(func(a: UnitInstance, b: UnitInstance) -> bool: return a.instance_id < b.instance_id)
    for unit: UnitInstance in sorted:
        _draw_unit(unit)

func _draw_unit(unit: UnitInstance) -> void:
    var center: Vector2 = _world_to_screen(unit.tactical_position)
    var radius: float = maxf(MIN_UNIT_PIXELS, _unit_radius(unit) * _px_per_unit)
    var color: Color = BattleUiStyle.owner_color(battle, unit.owner_id)
    draw_circle(center, radius, Color(color, 0.85))
    draw_arc(center, radius, 0.0, TAU, 48, color, 1.5, true)
    if unit.current_shield > 0:
        draw_arc(center, radius + 3.0, 0.0, TAU, 48, BattleUiStyle.COLOR_SHIELD, 2.0, true)
    if unit.instance_id == selected_unit_id:
        draw_arc(center, radius + 6.0, 0.0, TAU, 48, BattleUiStyle.COLOR_SELECT, 2.0, true)
    _draw_unit_hp_bar(unit, center, radius)
    if unit.is_squad:
        _draw_squad_count(unit, center)

func _draw_unit_hp_bar(unit: UnitInstance, center: Vector2, radius: float) -> void:
    var data: UnitData = unit.get_data()
    var max_armor: int = data.armor_points if data != null else maxi(1, unit.current_armor)
    if unit.is_squad:
        max_armor = maxi(1, unit.squad_members.size() * max_armor)
    var ratio: float = clampf(float(unit.total_armor()) / float(max_armor), 0.0, 1.0)
    var bar_rect: Rect2 = Rect2(center + Vector2(-radius, radius + 4.0), Vector2(radius * 2.0, 4.0))
    draw_rect(bar_rect, Color(0.0, 0.0, 0.0, 0.6))
    var fill: Rect2 = Rect2(bar_rect.position, Vector2(bar_rect.size.x * ratio, bar_rect.size.y))
    draw_rect(fill, BattleUiStyle.COLOR_HP_LOW.lerp(BattleUiStyle.COLOR_HP, ratio))

func _draw_squad_count(unit: UnitInstance, center: Vector2) -> void:
    var text: String = str(unit.living_members().size())
    var font: Font = ThemeDB.fallback_font
    var text_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, BattleUiStyle.FONT_SMALL)
    draw_string(font, center + Vector2(-text_size.x * 0.5, text_size.y * 0.35),
        text, HORIZONTAL_ALIGNMENT_LEFT, -1, BattleUiStyle.FONT_SMALL, Color.WHITE)

func _draw_selected_ranges() -> void:
    var unit: UnitInstance = _find_unit(selected_unit_id)
    if unit == null:
        return
    var data: UnitData = unit.get_data()
    if data == null:
        return
    var center: Vector2 = _world_to_screen(unit.tactical_position)
    if data.tactical_movement_range > 0.0:
        draw_arc(center, data.tactical_movement_range * _px_per_unit, 0.0, TAU, 64,
            BattleUiStyle.COLOR_MOVE, 1.5, true)
    if data.main_weapon_range > 0.0:
        draw_arc(center, data.main_weapon_range * _px_per_unit, 0.0, TAU, 64,
            BattleUiStyle.COLOR_RANGE, 1.0, true)

func _pick_unit(world_pos: Vector2) -> int:
    var best_id: int = GameConstants.INVALID_ID
    var best_distance: float = INF
    for unit: UnitInstance in battle.units:
        var threshold: float = maxf(MIN_PICK_RADIUS, _unit_radius(unit))
        var distance: float = unit.tactical_position.distance_to(world_pos)
        if distance <= threshold and distance < best_distance:
            best_distance = distance
            best_id = unit.instance_id
    return best_id

func _unit_radius(unit: UnitInstance) -> float:
    var data: UnitData = unit.get_data()
    return data.tactical_radius if data != null else MIN_PICK_RADIUS

func _find_unit(instance_id: int) -> UnitInstance:
    for unit: UnitInstance in battle.units:
        if unit.instance_id == instance_id:
            return unit
    return null