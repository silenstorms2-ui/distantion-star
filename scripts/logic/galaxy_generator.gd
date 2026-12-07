class_name GalaxyGenerator
extends RefCounted

static func generate(state: GameState, system_count: int, richness: float) -> void:
    var rng: RandomNumberGenerator = state.create_rng(GameConstants.INVALID_ID)
    for i: int in range(system_count):
        var system: SolarSystemData = SolarSystemGenerator.generate(state, rng, richness)
        state.galaxy.systems[system.system_id] = system
    _place_start_positions(state, rng)

# Стартовые позиции разносятся по противоположным краям галактики (детерминированно по seed).
static func _place_start_positions(state: GameState, rng: RandomNumberGenerator) -> void:
    var ids: Array[int] = state.galaxy.systems.keys()
    ids.sort()
    if ids.size() < 2:
        return
    var first: SolarSystemData = state.galaxy.systems[ids[0]]
    var last: SolarSystemData = state.galaxy.systems[ids[ids.size() - 1]]
    first.galaxy_position = Vector2(-rng.randf_range(60.0, 100.0), -rng.randf_range(60.0, 100.0))
    last.galaxy_position = -first.galaxy_position
    # TODO: выбор стартовых планет и разведочных флотов игроков
