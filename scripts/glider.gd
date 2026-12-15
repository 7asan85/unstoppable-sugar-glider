extends CharacterBody3D
@export var run_speed := 8.0
@export var jump_velocity := 8.5
@export var gravity := 22.0
@export var glide_gravity := 4.0
@export var glide_speed := 10.0
@export var dive_acceleration := 13.0
@export var dash_speed := 18.0
var health := 3
var dash_charges := 0
var dash_time := 0.0
var is_gliding := false

func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left","move_right","move_forward","move_back")
	var direction := Vector3(input.x,0,input.y)
	var grounded := is_on_floor()
	is_gliding = not grounded and Input.is_action_pressed("glide")
	if grounded:
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
	else:
		velocity.y -= (glide_gravity if is_gliding else gravity) * delta
		if is_gliding:
			velocity.y = max(velocity.y,-3.2)
			if Input.is_action_pressed("move_forward"):
				velocity.z -= dive_acceleration * delta
			if Input.is_action_pressed("move_back") and velocity.z < -2:
				velocity.y += 10 * delta
	var speed := glide_speed if is_gliding else run_speed
	velocity.x = move_toward(velocity.x,direction.x * speed,(7.0 if not grounded else 22.0) * delta)
	if not is_gliding or grounded:
		velocity.z = move_toward(velocity.z,direction.z * speed,(7.0 if not grounded else 22.0) * delta)
	if dash_time > 0:
		dash_time -= delta
	elif Input.is_action_just_pressed("dash") and dash_charges > 0:
		var dash_dir := direction
		if dash_dir.length() < 0.1:
			dash_dir = -global_transform.basis.z
		dash_dir.y = 0.15
		velocity = dash_dir.normalized() * dash_speed
		dash_time = 0.18
		dash_charges -= 1
	if direction.length() > 0.1:
		rotation.y = lerp_angle(rotation.y,atan2(-direction.x,-direction.z),8 * delta)
	move_and_slide()
	if global_position.y < -12:
		global_position = Vector3(0,2,2)
		velocity = Vector3.ZERO
		health = max(0,health - 1)
