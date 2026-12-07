class_name ColonyPanelUi
extends Control

signal build_requested(colony_id: int, unit_data_id: StringName)
signal production_requested(colony_id: int, unit_data_id: StringName)
signal queue_pause_requested(colony_id: int, item_id: int, paused: bool)

var colony: ColonyData = null
var planet: PlanetData = null

@onready var title_label: Label = $VBox/TitleLabel
@onready var resources_label: Label = $VBox/ResourcesLabel
@onready var forecast_label: Label = $VBox/ForecastLabel
@onready var queue_list: ItemList = $VBox/QueueList

func bind(target_colony: ColonyData, target_planet: PlanetData) -> void:
    colony = target_colony
    planet = target_planet
    if colony != null:
        colony.resources_changed.connect(_refresh)
    _refresh()

func _refresh() -> void:
    if colony == null or not is_inside_tree():
        return
    title_label.text = colony.colony_name if colony.colony_name != "" else "Колония #%d" % colony.colony_id
    resources_label.text = "URB %d/%d · EN %d/%d · POP %d/%d" % [
        colony.urb_stock, colony.get_urb_storage_max(),
        colony.energy, colony.get_energy_max(),
        colony.population, colony.get_population_max()]
    forecast_label.text = _format_forecast(EconomyManager.get_forecast(colony, planet))
    _refresh_queue()

func request_building(unit_data_id: StringName) -> void:
    build_requested.emit(colony.colony_id, unit_data_id)
    # TODO: ConstructionManager.request_building(colony, unit_data_id)

func request_unit(unit_data_id: StringName) -> void:
    production_requested.emit(colony.colony_id, unit_data_id)
    # TODO: ConstructionManager.request_unit(colony, unit_data_id)

func toggle_pause(item_id: int, paused: bool) -> void:
    queue_pause_requested.emit(colony.colony_id, item_id, paused)
    EconomyManager.request_pause_item(colony, item_id, paused)
    _refresh_queue()

func _refresh_queue() -> void:
    queue_list.clear()
    for item: QueueItem in colony.construction_queue + colony.production_queue:
        var state: String = "пауза" if item.is_paused else "%.0f%%" % (item.get_overall_progress() * 100.0)
        queue_list.add_item("%s [%s]" % [item.unit_data_id, state])

func _format_forecast(forecast: Dictionary) -> String:
    return "ΔURB %+d · ΔEN %+d · рост %+d" % [
        int(forecast.get("urb_net_next_turn", 0)),
        int(forecast.get("energy_net_next_turn", 0)),
        int(forecast.get("population_growth_next_turn", 0))]
