class_name SolarSystemGenerator
extends RefCounted

static func generate(state: GameState, rng: RandomNumberGenerator, richness: float) -> SolarSystemData:
    var system: SolarSystemData = SolarSystemData.new()
    system.system_id = state.allocate_id(&"system")
    system.galaxy_position = Vector2(rng.randf_range(-100.0, 100.0), rng.randf_range(-100.0, 100.0))
    system.star_type = rng.randi_range(0, SolarSystemData.StarType.size() - 1) as SolarSystemData.StarType
    system.asteroid_belts = rng.randi_range(0, 3)
    system.gas_clouds = rng.randi_range(0, 1)
    var planet_count: int = rng.randi_range(1, 12)
    for i: int in range(planet_count):
        var planet: PlanetData = PlanetData.new()
        planet.planet_id = state.allocate_id(&"planet")
        planet.system_id = system.system_id
        planet.size = rng.randi_range(0, PlanetData.PlanetSize.size() - 1) as PlanetData.PlanetSize
        planet.distance_from_star = float(i + 1)
        planet.urb_reserve_initial = ResourceCalculator.planet_reserve(planet.size, planet.distance_from_star, richness)
        planet.urb_reserve_remaining = planet.urb_reserve_initial
        system.planets[planet.planet_id] = planet
    return system
