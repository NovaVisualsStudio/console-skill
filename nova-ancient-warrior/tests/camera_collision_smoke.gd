extends SceneTree

const CameraCollision = preload("res://scripts/camera_collision.gd")


func _initialize() -> void:
	call_deferred("_run_camera_collision_smoke")


func _run_camera_collision_smoke() -> void:
	var root := Node3D.new()
	root.name = "CameraCollisionSmoke"
	get_root().add_child(root)

	var wall := StaticBody3D.new()
	wall.position = Vector3(0.0, 0.0, 5.0)
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.0, 4.0, 0.2)
	collision.shape = box
	wall.add_child(collision)
	root.add_child(wall)

	await physics_frame
	await physics_frame

	var world := root.get_world_3d()
	if world == null:
		_fail(root, "Camera collision test could not access the active World3D")
		return

	var origin := Vector3.ZERO
	var desired := Vector3(0.0, 0.0, 10.0)
	var resolved := CameraCollision.resolve(world, origin, desired)
	if resolved.z >= 4.8 or resolved.z <= 0.1:
		_fail(root, "Camera boom did not stop before an obstructing wall")
		return

	var clear_origin := Vector3(10.0, 0.0, 0.0)
	var clear_target := Vector3(10.0, 0.0, 10.0)
	var clear_result := CameraCollision.resolve(world, clear_origin, clear_target)
	if clear_result.distance_to(clear_target) > 0.001:
		_fail(root, "Camera boom changed a path with no obstruction")
		return

	var excluded: Array[RID] = [wall.get_rid()]
	var excluded_result := CameraCollision.resolve(world, origin, desired, excluded)
	if excluded_result.distance_to(desired) > 0.001:
		_fail(root, "Camera boom did not respect excluded player/body RIDs")
		return

	root.free()
	print("Camera collision smoke test passed: wall clearance, unobstructed path and excluded-body handling")
	quit(0)


func _fail(root: Node3D, message: String) -> void:
	push_error(message)
	root.free()
	quit(1)
