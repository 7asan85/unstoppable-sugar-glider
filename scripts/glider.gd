extends CharacterBody3D

@export var run_speed := 8.0
@export var jump_velocity := 8.5
@export var gravity := 22.0
@export var glide_gravity := 4.0
@export var glide_speed := 10.0
@export var dive_acceleration := 13.0
@export var lift_strength := 10.0
@export var dash_speed := 18.0
@export var dash_duration := 0.18

var health := 3
var dash_charges := 0
var dash_time := 0.0
var is_gliding := false
var in_thermal := false
var glide_momentum := 0.0
var facing := Vector3.FORWARD
var jump_requested := false

func request_jump() -> void:
	jump_requested = true

func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var camera_pivot := get_node_or_null("../CameraPivot") as Node3D
	var basis := camera_pivot.global_basis if camera_pivot != null else global_basis
	# Input.get_vector returns negative Y for forward; basis.z points backward.
	# Adding input.y therefore maps an upward joystick drag to camera-forward.
	var direction := (basis.x * input.x + basis.z * input.y)
	direction.y = 0.0
	direction = direction.normalized() if direction.length() > 0.05 else Vector3.ZERO
	var grounded := is_on_floor()
	is_gliding = not grounded and Input.is_action_pressed("glide")

	if grounded:
		glide_momentum = 0.0
		if jump_requested or Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
			jump_requested = false
	else:
		velocity.y -= (glide_gravity if is_gliding else gravity) * delta
		if is_gliding:
			velocity.y = maxf(velocity.y, -3.0)
			if Input.is_action_pressed("move_forward"):
				glide_momentum = minf(glide_momentum + dive_acceleration * delta, 12.0)
				velocity += -basis.z * dive_acceleration * delta
			if Input.is_action_pressed("move_back") and glide_momentum > 0.5:
				velocity.y += lift_strength * delta + glide_momentum * 0.18
				glide_momentum = maxf(0.0, glide_momentum - 5.0 * delta)
			if in_thermal:
				velocity.y += lift_strength * 1.6 * delta
		else:
			glide_momentum = move_toward(glide_momentum, 0.0, 4.0 * delta)

	var target_speed := glide_speed if is_gliding else run_speed
	var target_horizontal := direction * target_speed
	velocity.x = move_toward(velocity.x, target_horizontal.x, (7.0 if not grounded else 22.0) * delta)
	velocity.z = move_toward(velocity.z, target_horizontal.z, (7.0 if not grounded else 22.0) * delta)

	if dash_time > 0.0:
		dash_time = maxf(0.0, dash_time - delta)
	elif Input.is_action_just_pressed("dash") and dash_charges > 0:
		var dash_dir := direction
		if dash_dir.length() < 0.1:
			dash_dir = facing
		velocity = dash_dir.normalized() * dash_speed + Vector3.UP * 1.2
		dash_time = dash_duration
		dash_charges -= 1

	if direction.length() > 0.1:
		facing = direction
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 8.0 * delta)

	move_and_slide()
