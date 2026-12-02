extends RefCounted
## Resolves a third-person camera boom against world geometry without moving the player.

static func resolve(
	world: World3D,
	origin: Vector3,
	desired_position: Vector3,
	excluded_bodies: Array[RID] = [],
	clearance: float = 0.35
) -> Vector3:
	var direction := desired_position - origin
	var distance := direction.length()
	if world == null or distance <= 0.001:
		return desired_position

	var query := PhysicsRayQueryParameters3D.create(origin, desired_position)
	query.exclude = excluded_bodies
	query.collide_with_areas = false
	query.collide_with_bodies = true
	var hit := world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return desired_position

	var hit_position: Vector3 = hit["position"]
	var safe_distance := maxf(0.1, origin.distance_to(hit_position) - maxf(clearance, 0.0))
	return origin + direction / distance * minf(safe_distance, distance)
