class_name TechnologyData
extends Resource

@export var tech_id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export var cost_science: int = 0
@export var prerequisites: Array[StringName] = []
@export var unlocked_unit_ids: Array[StringName] = []
@export var modifiers: Array[TechModifier] = []
