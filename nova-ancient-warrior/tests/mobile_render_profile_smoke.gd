extends SceneTree

const MobileRenderProfile = preload("res://scripts/mobile_render_profile.gd")


func _initialize() -> void:
	var android_renderer := str(ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile", ""))
	var desktop_renderer := str(ProjectSettings.get_setting("rendering/renderer/rendering_method", ""))
	var mobile_width := int(ProjectSettings.get_setting("display/window/size/viewport_width.mobile", 0))
	var mobile_height := int(ProjectSettings.get_setting("display/window/size/viewport_height.mobile", 0))
	if android_renderer != "gl_compatibility":
		_fail("Android baseline must use GL Compatibility / OpenGL ES 3.0")
		return
	if desktop_renderer != "forward_plus":
		_fail("Desktop master renderer must remain Forward+")
		return
	if mobile_width != 1280 or mobile_height != 720:
		_fail("Android HD viewport must be 1280x720")
		return

	var environment := Environment.new()
	environment.glow_enabled = false
	environment.ambient_light_energy = 0.4
	var light := DirectionalLight3D.new()
	light.shadow_enabled = false
	var viewport := SubViewport.new()

	if MobileRenderProfile.tier_from_name("invalid") != MobileRenderProfile.QualityTier.BALANCED:
		_fail("Unknown quality names must fall back to Balanced", light, viewport)
		return
	if MobileRenderProfile.quality_name_from_tier(MobileRenderProfile.QualityTier.HIGH) != "high":
		_fail("Quality tier names do not round-trip", light, viewport)
		return

	MobileRenderProfile.apply(true, environment, light, viewport)
	if Engine.max_fps != MobileRenderProfile.ANDROID_FPS_CAP:
		_fail("Android FPS cap was not applied", light, viewport)
		return
	if not environment.glow_enabled or not light.shadow_enabled:
		_fail("Default Android profile must preserve High glow and key-light shadows", light, viewport)
		return
	if environment.ambient_light_energy < MobileRenderProfile.ANDROID_AMBIENT_FLOOR:
		_fail("Android ambient lighting is below the visual baseline", light, viewport)
		return
	if not is_equal_approx(viewport.scaling_3d_scale, MobileRenderProfile.BALANCED_RENDER_SCALE):
		_fail("Default Android profile must use the conservative Balanced render scale", light, viewport)
		return
	if not is_equal_approx(light.directional_shadow_max_distance, MobileRenderProfile.BALANCED_SHADOW_DISTANCE):
		_fail("Default Android profile must use Balanced shadow distance", light, viewport)
		return

	MobileRenderProfile.apply_quality_tier(MobileRenderProfile.QualityTier.BALANCED, environment, light, viewport)
	if not is_equal_approx(viewport.scaling_3d_scale, MobileRenderProfile.BALANCED_RENDER_SCALE):
		_fail("Balanced tier render scale is incorrect", light, viewport)
		return
	if not environment.glow_enabled or not light.shadow_enabled:
		_fail("Balanced tier must retain glow and directional shadows", light, viewport)
		return
	if not is_equal_approx(light.directional_shadow_max_distance, MobileRenderProfile.BALANCED_SHADOW_DISTANCE):
		_fail("Balanced tier shadow distance is incorrect", light, viewport)
		return

	MobileRenderProfile.apply_quality_tier(MobileRenderProfile.QualityTier.LOW, environment, light, viewport)
	if not is_equal_approx(viewport.scaling_3d_scale, MobileRenderProfile.LOW_RENDER_SCALE):
		_fail("Low tier render scale is incorrect", light, viewport)
		return
	if environment.glow_enabled or light.shadow_enabled:
		_fail("Low tier must disable the most expensive optional effects", light, viewport)
		return

	MobileRenderProfile.apply_quality_tier(MobileRenderProfile.QualityTier.HIGH, environment, light, viewport)
	if not is_equal_approx(viewport.scaling_3d_scale, MobileRenderProfile.HIGH_RENDER_SCALE):
		_fail("High tier render scale is incorrect", light, viewport)
		return

	environment.ambient_light_energy = 0.4
	MobileRenderProfile.apply(false, environment, light, viewport)
	if Engine.max_fps != MobileRenderProfile.DESKTOP_FPS_CAP:
		_fail("Desktop FPS cap was not applied", light, viewport)
		return
	if not environment.glow_enabled or not light.shadow_enabled:
		_fail("Desktop profile must retain High visual effects", light, viewport)
		return
	if not is_equal_approx(viewport.scaling_3d_scale, MobileRenderProfile.HIGH_RENDER_SCALE):
		_fail("Desktop profile must retain native 3D render scale", light, viewport)
		return
	if not is_equal_approx(environment.ambient_light_energy, 0.4):
		_fail("Android ambient-light floor must not alter desktop lighting", light, viewport)
		return

	viewport.free()
	light.free()
	print("Renderer and quality-tier smoke test passed: Balanced Android default, quality mapping, High/Balanced/Low tiers, desktop isolation")
	quit(0)


func _fail(message: String, light: DirectionalLight3D = null, viewport: SubViewport = null) -> void:
	if is_instance_valid(viewport):
		viewport.free()
	if is_instance_valid(light):
		light.free()
	push_error(message)
	quit(1)
