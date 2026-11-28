extends SceneTree

const CameraRigScript = preload("res://scripts/camera_rig.gd")


class PhysicsCameraProbe extends Node3D:
	var rig
	var wait_frames := 2

	func _physics_process(_delta: float) -> void:
		if wait_frames > 0:
			wait_frames -= 1
			return
		set_physics_process(false)
		var focus := Vector3(0.0, 1.0, 0.0)
		var blocked_target := Vector3(0.0, 1.0, 10.0)
		var safe_position: Vector3 = rig.resolve_position(
			get_world_3d().direct_space_state,
			focus,
			blocked_target
		)
		var safe_distance := focus.distance_to(safe_position)
		if safe_distance >= 4.9 or safe_distance < 0.65:
			push_error("Camera boom did not shorten safely in front of a wall: %.3f m" % safe_distance)
			get_tree().quit(1)
			return

		var clear_target := Vector3(10.0, 1.0, 10.0)
		var clear_position: Vector3 = rig.resolve_position(
			get_world_3d().direct_space_state,
			focus,
			clear_target
		)
		if not clear_position.is_equal_approx(clear_target):
			push_error("Camera boom shortened despite a clear line of sight")
			get_tree().quit(1)
			return
		print("Camera collision smoke test passed: wall obstruction shortened, clear ray preserved")
		get_tree().quit(0)


func _initialize() -> void:
	call_deferred("_run_camera_rig_smoke")


func _run_camera_rig_smoke() -> void:
	var rig = CameraRigScript.new()
	var default_offset: Vector3 = rig.get_offset(11.0)
	if not is_equal_approx(default_offset.length(), 11.0):
		_fail("Camera orbit offset did not preserve its configured distance")
		return
	if absf(default_offset.x) > 0.01 or absf(default_offset.y - 6.31) > 0.02 or absf(default_offset.z - 9.01) > 0.02:
		_fail("Default shoulder-camera offset does not match the approved rear three-quarter framing")
		return

	rig.apply_drag(Vector2(120.0, 35.0))
	var rotated_offset: Vector3 = rig.get_offset(11.0)
	if absf(rotated_offset.x) < 0.1 or is_equal_approx(rotated_offset.y, default_offset.y):
		_fail("Touch drag did not update camera yaw and pitch")
		return

	rig.apply_drag(Vector2(0.0, 100000.0))
	if not is_equal_approx(rig.pitch, CameraRigScript.MIN_PITCH):
		_fail("Camera pitch exceeded its minimum safe bound")
		return
	rig.apply_drag(Vector2(0.0, -100000.0))
	if not is_equal_approx(rig.pitch, CameraRigScript.MAX_PITCH):
		_fail("Camera pitch exceeded its maximum safe bound")
		return

	rig.apply_drag(Vector2(100000.0, 0.0))
	if rig.yaw < -PI or rig.yaw > PI:
		_fail("Camera yaw did not remain wrapped to a stable interval")
		return

	var world := Node3D.new()
	get_root().add_child(world)
	var wall := StaticBody3D.new()
	wall.position = Vector3(0.0, 1.0, 5.0)
	world.add_child(wall)
	var wall_shape := CollisionShape3D.new()
	var wall_box := BoxShape3D.new()
	wall_box.size = Vector3(4.0, 4.0, 0.2)
	wall_shape.shape = wall_box
	wall.add_child(wall_shape)

	var physics_probe := PhysicsCameraProbe.new()
	physics_probe.rig = rig
	world.add_child(physics_probe)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
