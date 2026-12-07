class_name UnitInfoPanel
extends PanelContainer

const PANEL_WIDTH: float = 340.0

var unit: UnitInstance = null

var _title: Label = null
var _subtitle: Label = null
var _armor_value: Label = null
var _armor_bar: ProgressBar = null
var _shield_value: Label = null
var _shield_bar: ProgressBar = null
var _weapons: Label = null
var _mobility: Label = null
var _status: Label = null
var _cargo: Label = null
var _squad_header: Label = null
var _squad_box: VBoxContainer = null
var _hint: Label = null
var _content: VBoxContainer = null

func _ready() -> void:
    custom_minimum_size.x = PANEL_WIDTH
    add_theme_stylebox_override("panel", BattleUiStyle.panel())
    var margin: MarginContainer = MarginContainer.new()
    add_child(margin)
    _content = VBoxContainer.new()
    _content.add_theme_constant_override("separation", 6)
    margin.add_child(_content)
    _hint = _make_label(BattleUiStyle.FONT_BODY, BattleUiStyle.COLOR_TEXT_DIM)
    _hint.text = "Выберите юнит на поле (ЛКМ)"
    _content.add_child(_hint)
    _build_content()
    clear()

func bind(target_unit: UnitInstance) -> void:
    unit = target_unit
    refresh()

func clear() -> void:
    unit = null
    refresh()

func refresh() -> void:
    var has_unit: bool = unit != null
    _hint.visible = not has_unit
    _content.get_child(1).visible = has_unit
    if not has_unit:
        return
    _refresh_header()
    _refresh_bars()
    _refresh_weapons()
    _refresh_squad()
    _refresh_cargo()

func _build_content() -> void:
    var body: VBoxContainer = VBoxContainer.new()
    body.add_theme_constant_override("separation", 6)
    _content.add_child(body)
    _title = _make_label(BattleUiStyle.FONT_TITLE, BattleUiStyle.COLOR_TEXT)
    _subtitle = _make_label(BattleUiStyle.FONT_SMALL, BattleUiStyle.COLOR_TEXT_DIM)
    body.add_child(_title)
    body.add_child(_subtitle)
    body.add_child(HSeparator.new())
    _armor_value = _make_label(BattleUiStyle.FONT_SMALL, BattleUiStyle.COLOR_TEXT)
    _armor_bar = _make_bar(BattleUiStyle.COLOR_HP)
    _shield_value = _make_label(BattleUiStyle.FONT_SMALL, BattleUiStyle.COLOR_TEXT)
    _shield_bar = _make_bar(BattleUiStyle.COLOR_SHIELD)
    body.add_child(_armor_value)
    body.add_child(_armor_bar)
    body.add_child(_shield_value)
    body.add_child(_shield_bar)
    body.add_child(HSeparator.new())
    _weapons = _make_label(BattleUiStyle.FONT_BODY, BattleUiStyle.COLOR_TEXT)
    _mobility = _make_label(BattleUiStyle.FONT_SMALL, BattleUiStyle.COLOR_TEXT_DIM)
    _status = _make_label(BattleUiStyle.FONT_SMALL, BattleUiStyle.COLOR_TEXT_DIM)
    _cargo = _make_label(BattleUiStyle.FONT_SMALL, BattleUiStyle.COLOR_TEXT_DIM)
    _squad_header = _make_label(BattleUiStyle.FONT_BODY, BattleUiStyle.COLOR_TEXT)
    _squad_box = VBoxContainer.new()
    for node: Node in [_weapons, _mobility, _status, _cargo, _squad_header, _squad_box]:
        body.add_child(node)

func _refresh_header() -> void:
    var data: UnitData = unit.get_data()
    _title.text = data.display_name if data != null and data.display_name != "" else String(unit.unit_data_id)
    var armor_class: String = "—"
    if data != null:
        armor_class = ["лёгкая", "средняя", "тяжёлая"][data.get_armor_class()]
    _subtitle.text = "ID %d · игрок %d · броня: %s%s" % [
        unit.instance_id, unit.owner_id, armor_class, " · СКВАД" if unit.is_squad else ""]

func _refresh_bars() -> void:
    var totals: Dictionary = _totals()
    _armor_value.text = "Броня  %d / %d" % [totals["armor_cur"], totals["armor_max"]]
    _armor_bar.max_value = maxi(1, totals["armor_max"])
    _armor_bar.value = totals["armor_cur"]
    var ratio: float = float(totals["armor_cur"]) / float(maxi(1, totals["armor_max"]))
    _armor_bar.add_theme_stylebox_override("fill",
        BattleUiStyle.bar_fill(BattleUiStyle.COLOR_HP_LOW.lerp(BattleUiStyle.COLOR_HP, ratio)))
    _shield_value.text = "Щит  %d / %d" % [totals["shield_cur"], totals["shield_max"]]
    _shield_bar.max_value = maxi(1, totals["shield_max"])
    _shield_bar.value = totals["shield_cur"]
    _shield_bar.visible = totals["shield_max"] > 0
    _shield_value.visible = totals["shield_max"] > 0

func _refresh_weapons() -> void:
    var data: UnitData = unit.get_data()
    if data == null:
        _weapons.text = "Оружие: нет данных"
        _mobility.text = ""
        return
    _weapons.text = "Осн.: %d×%d @ %.1f\nДоп.: %d×%d @ %.1f" % [
        data.main_weapon_shots, data.main_weapon_damage, data.main_weapon_range,
        data.secondary_weapon_shots, data.secondary_weapon_damage, data.secondary_weapon_range]
    _mobility.text = "Ход: %.1f · радиус: %.1f · опыт: %d" % [
        data.tactical_movement_range, data.tactical_radius, unit.experience]
    var flags: Array[String] = []
    if unit.acted_this_round:
        flags.append("действовал")
    if unit.shield_broken_this_round:
        flags.append("щит пробит")
    if data.is_immobile:
        flags.append("неподвижен")
    _status.text = "Статус: " + (", ".join(flags) if flags.size() > 0 else "готов")

func _refresh_squad() -> void:
    for child: Node in _squad_box.get_children():
        child.queue_free()
    _squad_header.visible = unit.is_squad
    _squad_box.visible = unit.is_squad
    if not unit.is_squad:
        return
    _squad_header.text = "Сквад: %d / %d живых" % [unit.living_members().size(), unit.squad_members.size()]
    for member: UnitInstance in unit.squad_members:
        var data: UnitData = member.get_data()
        var max_armor: int = data.armor_points if data != null else maxi(1, member.current_armor)
        var row: Label = _make_label(BattleUiStyle.FONT_SMALL,
            BattleUiStyle.COLOR_TEXT if not member.is_destroyed() else BattleUiStyle.COLOR_HP_LOW)
        row.text = "  #%d  %d/%d%s" % [member.instance_id, maxi(0, member.current_armor), max_armor,
            "  ✕" if member.is_destroyed() else ""]
        _squad_box.add_child(row)

func _refresh_cargo() -> void:
    _cargo.visible = unit.cargo_urb > 0 or unit.cargo_population > 0 or unit.embarked_units.size() > 0
    _cargo.text = "Груз: URB %d · POP %d · десант %d" % [
        unit.cargo_urb, unit.cargo_population, unit.embarked_units.size()]

func _totals() -> Dictionary:
    var data: UnitData = unit.get_data()
    if not unit.is_squad:
        return {
            "armor_cur": maxi(0, unit.current_armor),
            "armor_max": data.armor_points if data != null else maxi(1, unit.current_armor),
            "shield_cur": maxi(0, unit.current_shield),
            "shield_max": data.shield_max if data != null else 0,
        }
    var totals: Dictionary = {"armor_cur": 0, "armor_max": 0, "shield_cur": 0, "shield_max": 0}
    for member: UnitInstance in unit.squad_members:
        var member_data: UnitData = member.get_data()
        totals["armor_cur"] += maxi(0, member.current_armor)
        totals["armor_max"] += member_data.armor_points if member_data != null else 1
        totals["shield_cur"] += maxi(0, member.current_shield)
        totals["shield_max"] += member_data.shield_max if member_data != null else 0
    return totals

func _make_label(font_size: int, color: Color) -> Label:
    var label: Label = Label.new()
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return label

func _make_bar(fill_color: Color) -> ProgressBar:
    var bar: ProgressBar = ProgressBar.new()
    bar.custom_minimum_size.y = BattleUiStyle.BAR_HEIGHT
    bar.show_percentage = false
    bar.add_theme_stylebox_override("background", BattleUiStyle.bar_background())
    bar.add_theme_stylebox_override("fill", BattleUiStyle.bar_fill(fill_color))
    return bar