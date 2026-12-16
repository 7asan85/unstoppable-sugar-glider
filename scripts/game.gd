extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/glider.gd")
var levels: Array[Dictionary]
var player: CharacterBody3D
var hud: Label
var message_label: Label
var stage_index := 0
var checkpoint := Vector3(0, 2, 2)
var level_root: Node3D
var camera_pivot: Node3D
var boss_health := 3
var wind_phase := 0.0
var mobile_controls: Control
var boss_weakpoints: Array[Area3D] = []
var boss_active_index := 0
var boss_defeated := false
var boss_attack_timer := 4.0
var boss_attack_warning := false
var boss_attack_cooldown := 0.0
var boss_mesh: MeshInstance3D

func _ready() -> void:
	levels = CanopyLevels.all()
	_setup_environment()
	_player()
	_ui()
	_load_level(0)

func _process(delta: float) -> void:
	wind_phase += delta
	if is_instance_valid(player) and is_instance_valid(camera_pivot):
		camera_pivot.global_position = player.global_position + Vector3(0, 1.0, 0)
	if not is_instance_valid(player):
		return
	var level: Dictionary = levels[stage_index]
	var wind_strength: float = float(level.wind)
	if player.is_gliding:
		player.velocity.x += sin(wind_phase * 1.7) * wind_strength * delta
	hud.text = "STAGE %02d / 10  |  %s\nHEALTH: %d   DASH: UNLIMITED   WIND: %s" % [stage_index + 1, level.name, player.health, _wind_label(wind_strength)]
	if stage_index == 9 and not boss_defeated:
		_update_boss(delta)
	if player.global_position.y < -12.0:
		player.health -= 1
		_respawn(false)
	elif player.health <= 0:
		_respawn(false)

func _setup_environment() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.72, 0.62)
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	add_child(sun)

func _load_level(index: int) -> void:
	stage_index = clampi(index, 0, levels.size() - 1)
	if is_instance_valid(level_root):
		level_root.queue_free()
	level_root = Node3D.new()
	level_root.name = "Stage_%02d" % (stage_index + 1)
	add_child(level_root)
	var data: Dictionary = levels[stage_index]
	var tint: Color = data.theme
	var count: int = data.platforms
	var length: float = data.length
	checkpoint = Vector3(0, 2, 2)
	boss_health = 3
	boss_weakpoints.clear()
	boss_active_index = 0
	boss_defeated = false
	boss_attack_timer = 4.0
	boss_attack_warning = false
	boss_attack_cooldown = 0.0
	player.global_position = checkpoint
	player.velocity = Vector3.ZERO
	player.health = 3
	_box(level_root, Vector3(0, -0.8, 2), Vector3(18, 1.2, 14), tint.darkened(0.25))
	for i in range(count):
		var progress := float(i) / maxf(1.0, float(count - 1))
		var z := -4.0 - progress * (length - 8.0)
		var x := sin(float(i) * 1.63 + float(stage_index)) * (2.0 + float(stage_index) * 0.12)
		var y := 1.4 + float((i * 7 + stage_index) % 4) * 0.72
		var platform_pos := Vector3(x, y - 0.45, z)
		_box(level_root, platform_pos, Vector3(3.8, 0.65, 3.0), tint.lerp(Color(0.32,0.55,0.27), 0.45))
		if i % 2 == 0:
			_tree(level_root, platform_pos + Vector3(1.4, 0, -0.4), tint)
		if i > 1 and (i + stage_index) % 3 == 0:
			_hazard(level_root, platform_pos + Vector3(-0.25, 0.45, 0.15), data.kind)
		if i > 0 and i % 4 == 0:
			_add_checkpoint(level_root, Vector3(x, y + 0.5, z), i)
	for i in range(data.thermals):
		var t := float(i + 1) / float(data.thermals + 1)
		_thermal(level_root, Vector3(sin(t * 9.0 + stage_index) * 2.0, 2.3, -4.0 - t * (length - 8.0)))
	for i in range(data.nectar):
		var t := float(i + 1) / float(data.nectar + 1)
		var x := sin(t * 17.0 + stage_index) * 2.6
		var y := 3.0 + sin(t * 24.0) * 0.8
		_pickup(level_root, Vector3(x, y, -3.0 - t * (length - 6.0)))
	if stage_index == 9:
		_create_boss(Vector3(0, 5, -length + 5))
	else:
		_create_exit(Vector3(0, 3, -length + 2))
	message_label.text = "%s  —  %s" % [data.name, data.subtitle]
	message_label.visible = true
	get_tree().create_timer(3.0).timeout.connect(func(): message_label.visible = false)

func _box(parent: Node3D, pos: Vector3, size: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)

func _tree(parent: Node3D, pos: Vector3, tint: Color) -> void:
	var trunk := StaticBody3D.new()
	trunk.position = pos + Vector3(0, 2.1, 0)
	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.2
	mesh.bottom_radius = 0.34
	mesh.height = 4.2
	mesh_instance.mesh = mesh
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.30, 0.18, 0.10)
	mesh_instance.material_override = bark
	trunk.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.3
	shape.height = 4.2
	collision.shape = shape
	trunk.add_child(collision)
	parent.add_child(trunk)
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.25
	sphere.height = 2.2
	crown.mesh = sphere
	crown.position = pos + Vector3(0, 4.7, 0)
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = tint.lightened(0.18)
	crown.material_override = leaves
	parent.add_child(crown)

func _pickup(parent: Node3D, pos: Vector3) -> void:
	var area := Area3D.new()
	area.position = pos
	var mesh_instance := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.22
	mesh_instance.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25, 1.0, 0.75)
	mat.emission_enabled = true
	mat.emission = Color(0.1, 0.9, 0.55)
	mesh_instance.material_override = mat
	area.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.7
	collision.shape = shape
	area.add_child(collision)
	area.body_entered.connect(_collect.bind(area))
	parent.add_child(area)

func _collect(body: Node3D, item: Area3D) -> void:
	if body == player:
		item.queue_free()

func _hazard(parent: Node3D, pos: Vector3, kind: String) -> void:
	var area := Area3D.new()
	area.position = pos
	var mesh_instance := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.8
	cone.height = 1.35
	mesh_instance.mesh = cone
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.12, 0.16) if kind in ["flytrap", "toxic", "boss"] else Color(0.65, 0.2, 0.12)
	mat.emission_enabled = kind == "spore"
	if mat.emission_enabled:
		mat.emission = Color(0.2, 0.8, 0.9)
	mesh_instance.material_override = mat
	area.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.9
	collision.shape = shape
	area.add_child(collision)
	area.body_entered.connect(_hit)
	parent.add_child(area)

func _hit(body: Node3D) -> void:
	if body == player:
		player.health -= 1
		_respawn(false)

func _thermal(parent: Node3D, pos: Vector3) -> void:
	var area := Area3D.new()
	area.position = pos
	var mesh_instance := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 1.0
	cylinder.bottom_radius = 1.6
	cylinder.height = 6.0
	mesh_instance.mesh = cylinder
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25, 0.8, 1.0, 0.16)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = Color(0.08, 0.32, 0.6)
	mesh_instance.material_override = mat
	area.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 1.5
	shape.height = 6.0
	collision.shape = shape
	area.add_child(collision)
	area.body_entered.connect(_thermal_enter)
	area.body_exited.connect(_thermal_exit)
	parent.add_child(area)

func _thermal_enter(body: Node3D) -> void:
	if body == player:
		player.in_thermal = true

func _thermal_exit(body: Node3D) -> void:
	if body == player:
		player.in_thermal = false

func _add_checkpoint(parent: Node3D, pos: Vector3, number: int) -> void:
	var area := Area3D.new()
	area.position = pos
	var mesh_instance := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.35
	ring.outer_radius = 0.48
	mesh_instance.mesh = ring
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.75, 0.22)
	mat.emission_enabled = true
	mat.emission = Color(0.7, 0.35, 0.05)
	mesh_instance.material_override = mat
	area.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.0
	collision.shape = shape
	area.add_child(collision)
	area.body_entered.connect(func(body: Node3D):
		if body == player:
			checkpoint = pos + Vector3(0, 1.5, 0)
			message_label.text = "CHECKPOINT %d SAVED" % number
			message_label.visible = true
	)
	parent.add_child(area)

func _create_exit(pos: Vector3) -> void:
	var area := Area3D.new()
	area.position = pos
	var mesh_instance := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.9
	ring.outer_radius = 1.15
	mesh_instance.mesh = ring
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.3, 1.0, 0.65)
	mat.emission_enabled = true
	mat.emission = Color(0.1, 0.8, 0.4)
	mesh_instance.material_override = mat
	area.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.6
	collision.shape = shape
	area.add_child(collision)
	area.body_entered.connect(func(body: Node3D):
		if body == player:
			if stage_index < 9:
				_load_level(stage_index + 1)
			else:
				_load_level(0)
	)
	level_root.add_child(area)

func _create_boss(pos: Vector3) -> void:
	boss_mesh = MeshInstance3D.new()
	boss_mesh.name = "MotherTreeCore"
	var sphere := SphereMesh.new()
	sphere.radius = 4.0
	sphere.height = 8.0
	boss_mesh.mesh = sphere
	boss_mesh.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.22, 0.08, 0.12)
	mat.emission_enabled = true
	mat.emission = Color(0.18, 0.025, 0.04)
	boss_mesh.material_override = mat
	level_root.add_child(boss_mesh)
	for i in range(3):
		var weakpoint := Area3D.new()
		weakpoint.name = "Weakpoint_%d" % (i + 1)
		var angle := TAU * float(i) / 3.0
		weakpoint.position = pos + Vector3(cos(angle) * 3.2, sin(angle) * 1.8, -0.8)
		var target_mesh := MeshInstance3D.new()
		var target := SphereMesh.new()
		target.radius = 0.62
		target.height = 1.24
		target_mesh.mesh = target
		var glow := StandardMaterial3D.new()
		glow.albedo_color = Color(1.0, 0.35, 0.12)
		glow.emission_enabled = true
		glow.emission = Color(1.0, 0.12, 0.025)
		target_mesh.material_override = glow
		weakpoint.add_child(target_mesh)
		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = 1.1
		collision.shape = shape
		weakpoint.add_child(collision)
		level_root.add_child(weakpoint)
		boss_weakpoints.append(weakpoint)
	_refresh_boss_weakpoints()
	message_label.text = "MOTHER TREE: STRIKE THE GLOWING CORE!"
	message_label.visible = true

func _refresh_boss_weakpoints() -> void:
	for i in range(boss_weakpoints.size()):
		var point := boss_weakpoints[i]
		if not is_instance_valid(point):
			continue
		var mesh := point.get_child(0) as MeshInstance3D
		var mat := mesh.material_override as StandardMaterial3D
		if i < boss_active_index:
			point.visible = false
			point.monitoring = false
		elif i == boss_active_index:
			point.visible = true
			point.monitoring = true
			mat.albedo_color = Color(1.0, 0.35, 0.12)
			mat.emission = Color(1.0, 0.12, 0.025)
		else:
			point.visible = true
			point.monitoring = true
			mat.albedo_color = Color(0.35, 0.22, 0.12)
			mat.emission = Color(0.16, 0.06, 0.015)

func _update_boss(delta: float) -> void:
	boss_attack_cooldown = maxf(0.0, boss_attack_cooldown - delta)
	var attack_pressed := player.call("consume_attack") as bool
	var is_dashing := float(player.get("dash_time_left")) > 0.0
	if boss_active_index < boss_weakpoints.size() and boss_attack_cooldown <= 0.0:
		var target := boss_weakpoints[boss_active_index]
		if is_instance_valid(target):
			var distance := player.global_position.distance_to(target.global_position)
			if (attack_pressed and distance <= 4.2) or (is_dashing and distance <= 2.6):
				_boss_hit()
				boss_attack_cooldown = 0.65
	if boss_defeated:
		return
	boss_attack_timer -= delta
	if boss_attack_timer <= 0.0:
		if not boss_attack_warning:
			boss_attack_warning = true
			boss_attack_timer = 1.15
			message_label.text = "MOTHER TREE IS CHARGING! DODGE!"
			message_label.visible = true
		else:
			boss_attack_warning = false
			boss_attack_timer = 4.5
			if player.global_position.distance_to(boss_mesh.global_position) < 6.5:
				player.health -= 1
				message_label.text = "ROOT SHOCKWAVE HIT! KEEP MOVING!"
				message_label.visible = true
				_respawn(false)
			else:
				message_label.text = "YOU DODGED THE ROOT SHOCKWAVE!"
				message_label.visible = true

func _boss_hit() -> void:
	if boss_defeated or boss_active_index >= boss_weakpoints.size():
		return
	boss_health -= 1
	boss_active_index += 1
	_refresh_boss_weakpoints()
	if boss_health <= 0:
		boss_defeated = true
		if is_instance_valid(boss_mesh):
			boss_mesh.visible = false
		message_label.text = "MOTHER TREE DEFEATED! FLY TO THE ESCAPE RING!"
		message_label.visible = true
		_create_victory_exit()
	else:
		message_label.text = "WEAK POINT BROKEN! %d LEFT!" % boss_health
		message_label.visible = true

func _create_victory_exit() -> void:
	_create_exit(Vector3(0, 8, -float(levels[9].length) + 1))

func _player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 2, 2)
	_build_glider_visual(player)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.1
	collision.shape = shape
	player.add_child(collision)
	add_child(player)
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 4.0, 9.0)
	camera.rotation_degrees = Vector3(-16, 0, 0)
	camera.current = true
	camera_pivot.add_child(camera)

func _ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	mobile_controls = Control.new()
	mobile_controls.set_script(preload("res://scripts/mobile_controls.gd"))
	layer.add_child(mobile_controls)
	player.controls = mobile_controls
	hud = Label.new()
	hud.position = Vector2(24, 18)
	hud.add_theme_color_override("font_color", Color(1, 1, 1))
	hud.add_theme_font_size_override("font_size", 20)
	layer.add_child(hud)
	message_label = Label.new()
	message_label.position = Vector2(0, 120)
	message_label.anchor_left = 0.2
	message_label.anchor_right = 0.8
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 22)
	layer.add_child(message_label)

func _respawn(from_fall: bool) -> void:
	if from_fall and player.global_position.y > -12.0:
		return
	player.global_position = checkpoint
	player.velocity = Vector3.ZERO
	if player.health <= 0:
		player.health = 3
		message_label.text = "CAUGHT! RETURNING TO CHECKPOINT"
	else:
		message_label.text = "CHECKPOINT RESTORED"
	message_label.visible = true

func _wind_label(value: float) -> String:
	if value < 0.2:
		return "CALM"
	if value < 0.7:
		return "BREEZE"
	if value < 1.1:
		return "STRONG"
	return "GALE"


func _build_glider_visual(target: CharacterBody3D) -> void:
	var rig := Node3D.new()
	rig.name = "VisualRig"
	target.add_child(rig)
	var fur := _material(Color(0.43, 0.34, 0.27))
	var warm_fur := _material(Color(0.58, 0.43, 0.31))
	var cream := _material(Color(0.91, 0.82, 0.68))
	var dark := _material(Color(0.16, 0.105, 0.075))
	var stripe := _material(Color(0.20, 0.15, 0.12))
	var membrane := _material(Color(0.53, 0.34, 0.27))
	var pink := _material(Color(0.82, 0.48, 0.46))
	var eye_mat := _material(Color(0.008, 0.012, 0.018))
	eye_mat.roughness = 0.08
	var shine := _material(Color(1.0, 0.97, 0.88))
	# Compact, softly rounded body with pale underside.
	_add_sphere(rig, "Body", Vector3(0, 0.02, 0.02), Vector3(0.34, 0.43, 0.52), fur)
	_add_sphere(rig, "CreamBelly", Vector3(0, -0.13, -0.20), Vector3(0.265, 0.31, 0.34), cream)
	_add_sphere(rig, "BackStripe", Vector3(0, 0.31, 0.06), Vector3(0.075, 0.11, 0.43), stripe)
	# Head, mask markings, ears and characteristic oversized eyes.
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 0.43, -0.34)
	rig.add_child(head)
	_add_sphere(head, "HeadShape", Vector3(0, 0.015, 0), Vector3(0.36, 0.32, 0.32), warm_fur)
	_add_sphere(head, "ForeheadStripe", Vector3(0, 0.20, -0.12), Vector3(0.055, 0.16, 0.17), stripe)
	_add_sphere(head, "Muzzle", Vector3(0, -0.105, -0.245), Vector3(0.17, 0.12, 0.15), cream)
	_add_sphere(head, "Nose", Vector3(0, -0.065, -0.382), Vector3(0.055, 0.045, 0.045), pink)
	for side in [-1.0, 1.0]:
		_add_sphere(head, "EyeMask", Vector3(side * 0.205, 0.035, -0.205), Vector3(0.125, 0.15, 0.075), stripe)
		_add_sphere(head, "Eye", Vector3(side * 0.205, 0.045, -0.263), Vector3(0.091, 0.108, 0.065), eye_mat)
		_add_sphere(head, "EyeGlint", Vector3(side * 0.225 - 0.025, 0.085, -0.319), Vector3(0.027, 0.032, 0.018), shine)
		var ear := Node3D.new()
		ear.name = "EarLeft" if side < 0 else "EarRight"
		ear.position = Vector3(side * 0.285, 0.235, 0.015)
		ear.rotation.z = -side * 0.20
		head.add_child(ear)
		_add_sphere(ear, "EarOuter", Vector3.ZERO, Vector3(0.105, 0.16, 0.075), dark)
		_add_sphere(ear, "EarInner", Vector3(0, 0.005, -0.045), Vector3(0.066, 0.112, 0.027), pink)
		# Gliding membrane runs from wrist to ankle; thin panels remain visible in flight.
		var wing := Node3D.new()
		wing.name = "LeftWing" if side < 0 else "RightWing"
		wing.position = Vector3(side * 0.27, 0.10, -0.015)
		rig.add_child(wing)
		var panel := MeshInstance3D.new()
		var panel_mesh := BoxMesh.new()
		panel_mesh.size = Vector3(0.78, 0.025, 0.46)
		panel.mesh = panel_mesh
		panel.position = Vector3(side * 0.38, -0.015, 0.10)
		panel.rotation.z = side * -0.10
		panel.material_override = membrane
		wing.add_child(panel)
		var arm := Node3D.new()
		arm.name = "LeftArm" if side < 0 else "RightArm"
		arm.position = Vector3(side * 0.27, 0.05, -0.12)
		rig.add_child(arm)
		_add_capsule(arm, "ArmMesh", Vector3(side * 0.12, -0.12, -0.015), Vector3(0.07, 0.22, 0.075), warm_fur)
		_add_sphere(arm, "Hand", Vector3(side * 0.17, -0.22, -0.08), Vector3(0.09, 0.055, 0.09), pink)
		var leg := Node3D.new()
		leg.name = "LeftLeg" if side < 0 else "RightLeg"
		leg.position = Vector3(side * 0.19, -0.30, 0.16)
		rig.add_child(leg)
		_add_capsule(leg, "LegMesh", Vector3(0, -0.105, 0), Vector3(0.085, 0.20, 0.09), warm_fur)
		_add_sphere(leg, "Foot", Vector3(0, -0.21, -0.055), Vector3(0.105, 0.055, 0.13), pink)
		for toe in range(3):
			_add_sphere(leg, "Toe%d" % toe, Vector3((float(toe) - 1.0) * 0.052, -0.225, -0.15), Vector3(0.025, 0.025, 0.075), pink)
	# Long plush tail with a darker middle and pale tip.
	var tail := Node3D.new()
	tail.name = "Tail"
	tail.position = Vector3(0, -0.04, 0.42)
	rig.add_child(tail)
	_add_sphere(tail, "TailBase", Vector3(0, -0.04, 0.12), Vector3(0.13, 0.13, 0.20), warm_fur)
	_add_sphere(tail, "TailPlume", Vector3(0, -0.10, 0.40), Vector3(0.18, 0.17, 0.38), fur)
	_add_sphere(tail, "TailDarkBand", Vector3(0, -0.12, 0.66), Vector3(0.15, 0.14, 0.19), dark)
	_add_sphere(tail, "TailTip", Vector3(0, -0.14, 0.82), Vector3(0.16, 0.13, 0.18), cream)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.82
	return mat

func _add_sphere(parent: Node3D, node_name: String, pos: Vector3, scale_value: Vector3, mat: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.scale = scale_value * 2.0
	mesh_instance.material_override = mat
	parent.add_child(mesh_instance)

func _add_capsule(parent: Node3D, node_name: String, pos: Vector3, size_value: Vector3, mat: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.scale = size_value
	mesh_instance.material_override = mat
	parent.add_child(mesh_instance)
