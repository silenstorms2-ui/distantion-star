class_name TacticalUnitView
extends Node2D

var unit_instance: UnitInstance = null

func bind(instance: UnitInstance) -> void:
    unit_instance = instance
    position = instance.tactical_position
    queue_redraw()

func _draw() -> void:
    if unit_instance == null:
        return
    var data: UnitData = unit_instance.get_data()
    if data == null:
        return
    draw_circle(Vector2.ZERO, data.tactical_radius, Color(0.2, 0.6, 1.0, 0.4))
