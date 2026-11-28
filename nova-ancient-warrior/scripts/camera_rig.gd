extends RefCounted
## Shoulder-camera orbit math and physics-space obstruction resolution.

const DEFAULT_PITCH := -0.6108652382 # -35 degrees
const MIN_PITCH := -1.1693705988 # -67 degrees
const MAX_PITCH := -0.2443460953 # -14 degrees
const YAW_SENSITIVITY := 0.005
const PITCH_SENSITIVITY := 0.003
const COLLISION_CLEARANCE := 0.32
const MIN_COLLISION_DISTANCE := 0.65

var yaw := 0.0
var pitch := DEFAULT_PITCH


func apply_drag(relative_motion: Vector2) -> void:
	yaw = wrapf(yaw - relative_motion.x * YAW_SENSITIVITY, -PI, PI)
	pitch = clampf(pitch - relative_motion.y * PITCH_SENSITIVITY, MIN_PITCH, MAX_PITCH)


func get_offset(distance: float) -> Vector3:
	var safe_distance := maxf(distance, 0.1)
	return Vector3(0.0, 0.0, safe_distance).rotated(Vector3.RIGHT, pitch).rotated(Vector3.UP, yaw)


func resolve_position(
	space_state: PhysicsDirectSpaceState3D,
	focus: Vector3,
	desired_position: Vector3,
	excluded_rids: Array[RID] = []
) -> Vector3:
	if space_state == null:
		return desired_position
	var ray_length := focus.distance_to(desired_position)
	if ray_length <= MIN_COLLISION_DISTANCE:
		return desired_position
	var query := PhysicsRayQueryParameters3D.create(focus, desired_position, 1, excluded_rids)
	query.collide_with_bodies = true
	query.collide_with_areas = false
	var hit := space_state.intersect_ray(query)
	if hit.is_empty():
		return desired_position
	var hit_position: Vector3 = hit["position"]
	var direction := (desired_position - focus).normalized()
	var safe_length := maxf(MIN_COLLISION_DISTANCE, focus.distance_to(hit_position) - COLLISION_CLEARANCE)
	return focus + direction * minf(safe_length, ray_length)
