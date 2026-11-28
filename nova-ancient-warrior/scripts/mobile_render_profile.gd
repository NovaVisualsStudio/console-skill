extends RefCounted
## Android uses Godot Compatibility / OpenGL ES 3.0 as the broad-device baseline.
## Desktop keeps Forward+. Quality tiers change only the 3D render buffer and selected effects;
## UI remains at native viewport resolution.

enum QualityTier {
	LOW,
	BALANCED,
	HIGH
}

const ANDROID_FPS_CAP := 60
const DESKTOP_FPS_CAP := 60
const ANDROID_AMBIENT_FLOOR := 0.62

const LOW_RENDER_SCALE := 0.70
const BALANCED_RENDER_SCALE := 0.88
const HIGH_RENDER_SCALE := 1.0

const LOW_SHADOW_DISTANCE := 28.0
const BALANCED_SHADOW_DISTANCE := 42.0
const HIGH_SHADOW_DISTANCE := 60.0


static func apply(
	is_android: bool,
	world_environment: Environment,
	key_light: DirectionalLight3D,
	viewport: Viewport = null,
	quality_tier: int = QualityTier.BALANCED
) -> void:
	Engine.max_fps = ANDROID_FPS_CAP if is_android else DESKTOP_FPS_CAP
	if is_android:
		apply_quality_tier(quality_tier, world_environment, key_light, viewport, ANDROID_AMBIENT_FLOOR)
	else:
		apply_quality_tier(QualityTier.HIGH, world_environment, key_light, viewport)


static func tier_from_name(quality_name: String) -> int:
	match quality_name.strip_edges().to_lower():
		"low":
			return QualityTier.LOW
		"balanced":
			return QualityTier.BALANCED
		"high":
			return QualityTier.HIGH
		_:
			return QualityTier.BALANCED


static func quality_name_from_tier(quality_tier: int) -> String:
	match quality_tier:
		QualityTier.LOW:
			return "low"
		QualityTier.HIGH:
			return "high"
		_:
			return "balanced"


static func apply_quality_tier(
	quality_tier: int,
	world_environment: Environment,
	key_light: DirectionalLight3D,
	viewport: Viewport = null,
	ambient_floor: float = 0.0
) -> void:
	var render_scale := HIGH_RENDER_SCALE
	var glow_enabled := true
	var shadows_enabled := true
	var shadow_distance := HIGH_SHADOW_DISTANCE

	match quality_tier:
		QualityTier.LOW:
			render_scale = LOW_RENDER_SCALE
			glow_enabled = false
			shadows_enabled = false
			shadow_distance = LOW_SHADOW_DISTANCE
		QualityTier.BALANCED:
			render_scale = BALANCED_RENDER_SCALE
			shadow_distance = BALANCED_SHADOW_DISTANCE
		_:
			quality_tier = QualityTier.HIGH

	if world_environment != null:
		world_environment.glow_enabled = glow_enabled
		if ambient_floor > 0.0:
			world_environment.ambient_light_energy = maxf(world_environment.ambient_light_energy, ambient_floor)

	if key_light != null:
		key_light.shadow_enabled = shadows_enabled
		key_light.directional_shadow_max_distance = shadow_distance

	if viewport != null:
		viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		viewport.scaling_3d_scale = render_scale
