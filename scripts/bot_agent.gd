extends CharacterBody3D

@export var walk_speed := 3.0
var gravity := float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var target := Vector3.ZERO
var wait_time := 0.0
var player_ref: Node3D
var bot_index := 0
var plane_offset := 0.0
var tagged_out := false
var outside_zone_time := 0.0
var tag_cooldown := 0.0
var dropping := true
var visual: MeshInstance3D

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.7
	collision.shape = capsule
	collision.position.y = 0.85
	add_child(collision)
	visual = MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.36
	mesh.height = 1.65
	visual.mesh = mesh
	visual.position.y = 0.85
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.from_hsv(fposmod(float(bot_index)*0.071,1.0),0.55,0.82)
	visual.material_override = material
	add_child(visual)
	_choose_target()

func _physics_process(delta: float) -> void:
	if tagged_out:
		return
	if tag_cooldown>0:
		tag_cooldown-=delta
	if dropping:
		velocity.y=-10.5
		if global_position.y<=2.0:
			dropping=false
		move_and_slide()
		return
	if not is_on_floor():
		velocity.y-=gravity*delta
	wait_time-=delta
	var direction := target-global_position
	direction.y=0
	if direction.length()<2.0 or wait_time<=0:
		_choose_target()
		direction=target-global_position
		direction.y=0
	if direction.length()>0.2:
		direction=direction.normalized()
		velocity.x=direction.x*walk_speed
		velocity.z=direction.z*walk_speed
		visual.rotation.y=atan2(direction.x,direction.z)
	else:
		velocity.x=move_toward(velocity.x,0,walk_speed*delta*3)
		velocity.z=move_toward(velocity.z,0,walk_speed*delta*3)
	move_and_slide()
	_try_tag_player()

func begin_landing() -> void:
	dropping=true

func _choose_target() -> void:
	target=Vector3(randf_range(-220,220),0,randf_range(-220,220))
	wait_time=randf_range(4.0,10.0)

func _try_tag_player() -> void:
	if tag_cooldown>0 or not is_instance_valid(player_ref):
		return
	if global_position.distance_to(player_ref.global_position)<2.8 and player_ref.has_method("apply_tag"):
		tag_cooldown=3.0
		player_ref.apply_tag()
