class_name TechModifier
extends Resource

enum Operation { ADD, MUL }
enum StatTarget {
    ARMOR, SHIELD_MAX, SHIELD_REGEN, MAIN_DAMAGE, SECONDARY_DAMAGE,
    WEAPON_RANGE, TAX, URB_MINING, POPULATION_GROWTH, ENERGY_STORAGE,
    HYPER_SPEED, CARGO_CAPACITY, CONSTRUCTION_SPEED,
}

@export var target: StatTarget = StatTarget.ARMOR
@export var operation: Operation = Operation.ADD
@export var value: float = 0.0
