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
var jump_buffer_time := 0.0
var coyote_time := 0.0
var mobile_glide_held := false
var mobile_move_vector := Vector2.ZERO
var mobile_dash_requested := false

func request_jump() -> void:
	jump_requested = true
	jump_buffer_time = 0.22

func set_mobile_action(action: String, pressed: bool) -> void:
	if action == "jump" and pressed:
		request_jump()
	elif action == "glide":
		mobile_glide_held = pressed
		if pressed and is_on_floor():
			request_jump()
	elif action == "dash" and pressed:
		mobile_dash_requested = true

func set_mobile_move(value: Vector2) -> void:
	mobile_move_vector = value.limit_length(1.0)

func _physics_process(delta: float) -> void:
	var input := (Input.get_vector("move_left", "move_right", "move_forward", "move_back") + mobile_move_vector).limit_length(1.0)
	var camera_pivot := get_node_or_null("../CameraPivot") as Node3D
	var basis := camera_pivot.global_basis if camera_pivot != null else global_basis
	# Input.get_vector returns negative Y for forward; basis.z points backward.
	# Adding input.y therefore maps an upward joystick drag to camera-forward.
	var direction := (basis.x * input.x + basis.z * input.y)
	direction.y = 0.0
	direction = direction.normalized() if direction.length() > 0.05 else Vector3.ZERO
	var grounded := is_on_floor()
	if grounded:
		coyote_time = 0.16
	else:
		coyote_time = maxf(0.0, coyote_time - delta)

	if jump_requested or Input.is_action_just_pressed("jump"):
		jump_buffer_time = 0.22
		jump_requested = false
	else:
		jump_buffer_time = maxf(0.0, jump_buffer_time - delta)

	# Glide can be held while running: it queues a small take-off jump,
	# then opens the membranes as soon as the player leaves the ground.
	var glide_held := mobile_glide_held or Input.is_action_pressed("glide")
	if grounded and glide_held and jump_buffer_time <= 0.0:
		jump_buffer_time = 0.12

	if jump_buffer_time > 0.0 and coyote_time > 0.0:
		velocity.y = jump_velocity
		jump_buffer_time = 0.0
		coyote_time = 0.0
		grounded = false

	is_gliding = not grounded and glide_held
	if grounded:
		glide_momentum = 0.0
	else:
		velocity.y -= (glide_gravity if is_gliding else gravity) * delta
		if is_gliding:
			velocity.y = maxf(velocity.y, -3.0)
			if Input.is_action_pressed("move_forward") or Input.is_action_pressed("move_back"):
				var forward_input := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
				if forward_input > 0.1:
					glide_momentum = minf(glide_momentum + dive_acceleration * delta, 12.0)
					velocity += -basis.z * dive_acceleration * delta
				elif forward_input < -0.1 and glide_momentum > 0.5:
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
	elif (mobile_dash_requested or Input.is_action_just_pressed("dash")) and dash_charges > 0:
		mobile_dash_requested = false
		var dash_dir := direction
		if dash_dir.length() < 0.1:
			dash_dir = facing
		velocity = dash_dir.normalized() * dash_speed + Vector3.UP * 1.2
		dash_time = dash_duration
		dash_charges -= 1
	else:
		mobile_dash_requested = false

	if direction.length() > 0.1:
		facing = direction
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 8.0 * delta)

	move_and_slide()


func _process(delta: float) -> void:
	var rig := get_node_or_null("VisualRig") as Node3D
	if rig == null:
		return
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var moving := horizontal_speed > 0.7
	var airborne := not is_on_floor()
	var gliding := airborne and is_gliding
	var t := float(Time.get_ticks_msec()) / 1000.0
	var left_wing := rig.get_node_or_null("LeftWing") as Node3D
	var right_wing := rig.get_node_or_null("RightWing") as Node3D
	var left_arm := rig.get_node_or_null("LeftArm") as Node3D
	var right_arm := rig.get_node_or_null("RightArm") as Node3D
	var left_leg := rig.get_node_or_null("LeftLeg") as Node3D
	var right_leg := rig.get_node_or_null("RightLeg") as Node3D
	var tail := rig.get_node_or_null("Tail") as Node3D
	var head := rig.get_node_or_null("Head") as Node3D
	var wing_spread := 1.05 if gliding else (0.48 if airborne else 0.12)
	var flap := sin(t * (10.0 if airborne else 5.0)) * (0.32 if airborne and not gliding else 0.07)
	if left_wing:
		left_wing.rotation.z = lerp_angle(left_wing.rotation.z, wing_spread + flap, delta * 9.0)
	if right_wing:
		right_wing.rotation.z = lerp_angle(right_wing.rotation.z, -wing_spread - flap, delta * 9.0)
	if left_arm:
		left_arm.rotation.x = lerp_angle(left_arm.rotation.x, (-0.55 if gliding else (sin(t * 10.0) * 0.55 if moving and not airborne else 0.0)), delta * 10.0)
	if right_arm:
		right_arm.rotation.x = lerp_angle(right_arm.rotation.x, (-0.55 if gliding else (-sin(t * 10.0) * 0.55 if moving and not airborne else 0.0)), delta * 10.0)
	if left_leg:
		left_leg.rotation.x = lerp_angle(left_leg.rotation.x, (sin(t * 10.0) * 0.65 if moving and not airborne else (-0.35 if airborne else 0.0)), delta * 12.0)
	if right_leg:
		right_leg.rotation.x = lerp_angle(right_leg.rotation.x, (-sin(t * 10.0) * 0.65 if moving and not airborne else (-0.35 if airborne else 0.0)), delta * 12.0)
	if tail:
		tail.rotation.z = sin(t * 2.4) * 0.18
		tail.rotation.x = 0.15 + sin(t * 1.7) * 0.08
	if head:
		head.rotation.x = -0.08 if gliding else sin(t * 1.8) * 0.025
	rig.position.y = 0.04 + (sin(t * 12.0) * 0.035 if moving and not airborne else sin(t * 2.0) * 0.025)
	rig.rotation.z = lerp(rig.rotation.z, clampf(-velocity.x * 0.025, -0.18, 0.18), delta * 7.0)
