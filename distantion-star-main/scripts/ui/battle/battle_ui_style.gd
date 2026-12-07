class_name BattleUiStyle
extends RefCounted

const COLOR_BG: Color = Color(0.06, 0.07, 0.10)
const COLOR_FIELD: Color = Color(0.10, 0.12, 0.16)
const COLOR_FRAME: Color = Color(0.45, 0.55, 0.70)
const COLOR_GRID: Color = Color(1.0, 1.0, 1.0, 0.05)
const COLOR_ATTACKER: Color = Color(0.30, 0.62, 1.00)
const COLOR_DEFENDER: Color = Color(1.00, 0.42, 0.34)
const COLOR_NEUTRAL: Color = Color(0.60, 0.60, 0.60)
const COLOR_SELECT: Color = Color(1.0, 1.0, 1.0, 0.9)
const COLOR_MOVE: Color = Color(1.0, 0.85, 0.30, 0.7)
const COLOR_RANGE: Color = Color(1.0, 0.55, 0.20, 0.4)
const COLOR_SHIELD: Color = Color(0.35, 0.85, 1.00, 0.8)
const COLOR_TEXT: Color = Color(0.92, 0.94, 0.97)
const COLOR_TEXT_DIM: Color = Color(0.62, 0.66, 0.72)
const COLOR_HP: Color = Color(0.35, 0.80, 0.45)
const COLOR_HP_LOW: Color = Color(0.85, 0.30, 0.25)
const COLOR_PANEL: Color = Color(0.12, 0.14, 0.19, 0.96)

const FONT_TITLE: int = 20
const FONT_BODY: int = 14
const FONT_SMALL: int = 12
const BAR_HEIGHT: float = 10.0

static func panel() -> StyleBoxFlat:
    var style: StyleBoxFlat = StyleBoxFlat.new()
    style.bg_color = COLOR_PANEL
    style.border_color = COLOR_FRAME
    style.set_border_width_all(1)
    style.set_corner_radius_all(6)
    style.set_content_margin_all(12.0)
    return style

static func bar_background() -> StyleBoxFlat:
    var style: StyleBoxFlat = StyleBoxFlat.new()
    style.bg_color = Color(0.0, 0.0, 0.0, 0.5)
    style.set_corner_radius_all(3)
    return style

static func bar_fill(color: Color) -> StyleBoxFlat:
    var style: StyleBoxFlat = StyleBoxFlat.new()
    style.bg_color = color
    style.set_corner_radius_all(3)
    return style

static func owner_color(battle: BattleState, owner_id: int) -> Color:
    if owner_id == battle.attacker_player_id:
        return COLOR_ATTACKER
    if owner_id == battle.defender_player_id:
        return COLOR_DEFENDER
    return COLOR_NEUTRAL