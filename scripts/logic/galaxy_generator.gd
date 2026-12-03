class_name GalaxyGenerator
extends RefCounted

static func generate(state: GameState, system_count: int, richness: float) -> void:
    var rng: RandomNumberGenerator = state.create_rng(GameConstants.INVALID_ID)
    for i: int in range(system_count):
        var system: SolarSystemData = SolarSystemGenerator.generate(state, rng, richness)
        state.galaxy.systems[system.system_id] = system
    # TODO: разнести стартовые системы игрока и AI на максимальное расстояние