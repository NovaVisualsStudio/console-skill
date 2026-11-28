extends SceneTree

const CameraRigScript = preload("res://scripts/camera_rig.gd")


func _initialize() -> void:
	call_deferred("_run_camera_rig_smoke")


func _run_camera_rig_smoke() -> void:
	var rig = CameraRigScript.new()
	var default_offset: Vector3 = rig.get_offset(11.0)
	if not is_equal_approx(default_offset.length(), 11.0):
		_fail("Camera orbit offset did not preserve its configured distance")
		return
	if absf(default_offset.x) > 0.01 or not is_equal_approx(default_offset.y, 6.31) or not is_equal_approx(default_offset.z, 9.01):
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

	print("Camera rig smoke test passed: shoulder framing, orbit drag, pitch clamps and yaw wrapping")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
