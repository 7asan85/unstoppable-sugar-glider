extends Node3D
const PLAYER_SCRIPT = preload("res://scripts/glider.gd")
var player: CharacterBody3D
var nectar_label: Label
var hud: Label
var nectar := 0

func _ready() -> void:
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
	_box(Vector3(0,-0.5,0), Vector3(16,1,12), Color(0.2,0.42,0.22))
	for i in range(7):
		var p := Vector3(-8.0 + i * 2.7, 2.0 + (i % 2), -8.0 - (i % 3) * 3.5)
		_box(p, Vector3(3.2,0.55,2.6), Color(0.24,0.52,0.27))
		_tree(p + Vector3(1.1,0,-1))
	for i in range(8):
		_pickup(Vector3(-6.0 + i * 1.8, 3.0 + sin(i) * 0.8, -5.0 - i * 1.4))
	_hazard(Vector3(4,0.5,-9))
	_player()
	_ui()

func _process(_delta: float) -> void:
	if is_instance_valid(player) and is_instance_valid(hud):
		hud.text = "Health: %d | %s" % [player.health, "GLIDING" if player.is_gliding else "FLIGHT READY"]

func _box(pos: Vector3, size: Vector3, tint: Color) -> void:
	var b := StaticBody3D.new()
	b.position = pos
	var m := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	m.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	m.material_override = mat
	b.add_child(m)
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	c.shape = s
	b.add_child(c)
	add_child(b)

func _tree(pos: Vector3) -> void:
	var trunk := StaticBody3D.new()
	trunk.position = pos + Vector3(0,2.5,0)
	var trunk_mesh := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.22
	cm.bottom_radius = 0.38
	cm.height = 5
	trunk_mesh.mesh = cm
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.3,0.18,0.1)
	trunk_mesh.material_override = bark
	trunk.add_child(trunk_mesh)
	var trunk_collision := CollisionShape3D.new()
	var trunk_shape := CylinderShape3D.new()
	trunk_shape.radius = 0.32
	trunk_shape.height = 5
	trunk_collision.shape = trunk_shape
	trunk.add_child(trunk_collision)
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.25
	sm.height = 2.2
	crown.mesh = sm
	crown.position = pos + Vector3(0,5.1,0)
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.1,0.38,0.18)
	crown.material_override = leaves
	add_child(crown)

func _pickup(pos: Vector3) -> void:
	var a := Area3D.new()
	a.position = pos
	var m := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.22
	m.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25,1,0.75)
	mat.emission_enabled = true
	mat.emission = Color(0.1,0.9,0.55)
	m.material_override = mat
	a.add_child(m)
	var c := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.7
	c.shape = shape
	a.add_child(c)
	a.body_entered.connect(_collect.bind(a))
	add_child(a)

func _collect(body: Node3D, item: Area3D) -> void:
	if body == player:
		nectar += 1
		player.dash_charges += 1
		nectar_label.text = "Nectar / Dash charges: %d" % nectar
		item.queue_free()

func _hazard(pos: Vector3) -> void:
	var a := Area3D.new()
	a.position = pos
	var m := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0
	cone.bottom_radius = 0.75
	cone.height = 1.2
	m.mesh = cone
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.8,0.1,0.12)
	m.material_override = mat
	a.add_child(m)
	var c := CollisionShape3D.new()
	var s := CylinderShape3D.new()
	s.radius = 0.8
	s.height = 1.4
	c.shape = s
	a.add_child(c)
	a.body_entered.connect(_hit)
	add_child(a)

func _hit(body: Node3D) -> void:
	if body == player:
		player.health = max(0, player.health - 1)
		player.global_position = Vector3(0,2,2)
		player.velocity = Vector3.ZERO

func _player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0,2,2)
	var m := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.1
	m.mesh = capsule
	var fur := StandardMaterial3D.new()
	fur.albedo_color = Color(0.72,0.48,0.28)
	m.material_override = fur
	player.add_child(m)
	var c := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.1
	c.shape = shape
	player.add_child(c)
	add_child(player)
	var camera := Camera3D.new()
	camera.position = Vector3(0,5,10)
	camera.rotation_degrees = Vector3(-18,0,0)
	camera.current = true
	player.add_child(camera)

func _ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(24,20)
	hud.add_theme_font_size_override("font_size",22)
	hud.text = "Health: 3"
	layer.add_child(hud)
	nectar_label = Label.new()
	nectar_label.position = Vector2(24,54)
	nectar_label.add_theme_font_size_override("font_size",20)
	nectar_label.text = "Nectar / Dash charges: 0"
	layer.add_child(nectar_label)
	_add_touch_button(layer, "◀", "move_left", Vector2(24,-104), false)
	_add_touch_button(layer, "▶", "move_right", Vector2(124,-104), false)
	_add_touch_button(layer, "▲", "move_forward", Vector2(74,-204), false)
	_add_touch_button(layer, "▼", "move_back", Vector2(74,-104), false)
	_add_touch_button(layer, "JUMP", "jump", Vector2(-220,-104), true)
	_add_touch_button(layer, "GLIDE", "glide", Vector2(-120,-104), true)
	_add_touch_button(layer, "DASH", "dash", Vector2(-170,-204), true)

func _add_touch_button(layer: CanvasLayer, caption: String, action: String, offset: Vector2, right_side: bool) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(88,76)
	button.add_theme_font_size_override("font_size", 18)
	button.modulate = Color(1,1,1,0.82)
	if right_side:
		button.anchor_left = 1.0
		button.anchor_right = 1.0
	else:
		button.anchor_left = 0.0
		button.anchor_right = 0.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_top = offset.y
	button.offset_right = offset.x + 88
	button.offset_bottom = offset.y + 76
	button.button_down.connect(_press_action.bind(action))
	button.button_up.connect(_release_action.bind(action))
	layer.add_child(button)

func _press_action(action: String) -> void:
	Input.action_press(action)

func _release_action(action: String) -> void:
	Input.action_release(action)
