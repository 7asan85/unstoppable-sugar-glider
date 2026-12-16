extends CharacterBody3D

# Passive prototype actor: all player locomotion and action controls removed.
# Gravity and collision remain so the character is still part of the 3D scene.
var health := 3

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 22.0 * delta
	else:
		velocity.y = 0.0
	velocity.x = 0.0
	velocity.z = 0.0
	move_and_slide()

func _process(delta: float) -> void:
	var rig := get_node_or_null("VisualRig") as Node3D
	if rig == null:
		return
	var t := float(Time.get_ticks_msec()) / 1000.0
	var tail := rig.get_node_or_null("Tail") as Node3D
	var head := rig.get_node_or_null("Head") as Node3D
	if tail:
		tail.rotation.z = sin(t * 1.6) * 0.12
		tail.rotation.x = 0.12 + sin(t * 1.2) * 0.05
	if head:
		head.rotation.x = sin(t * 0.9) * 0.018
	rig.position.y = 0.025 + sin(t * 1.8) * 0.018
