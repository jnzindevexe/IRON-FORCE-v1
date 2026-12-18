extends CharacterBody3D

const VISUAL_FACTORY = preload("res://scripts/visual_factory.gd")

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
var visual: Node3D
var animation_clock := 0.0
var parachute: Node3D

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.7
	collision.shape = capsule
	collision.position.y = 0.85
	add_child(collision)
	var hue := fposmod(float(bot_index)*0.071,1.0)
	var uniform := Color.from_hsv(hue,0.55,0.78)
	visual = VISUAL_FACTORY.create_character(uniform,uniform.lightened(0.30),Color("#c99472"),true)
	visual.position.y = 0.85
	visual.scale = Vector3(0.9,0.72,0.9)
	add_child(visual)
	parachute = VISUAL_FACTORY.create_parachute(uniform.lightened(0.2))
	add_child(parachute)
	_choose_target()

func _physics_process(delta: float) -> void:
	if tagged_out:
		return
	if tag_cooldown>0:
		tag_cooldown-=delta
	if dropping:
		velocity.y=-10.5
		move_and_slide()
		if global_position.y<=2.0:
			dropping=false
			parachute.visible=false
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
	_animate_character(delta)
	_try_tag_player()

func begin_landing() -> void:
	dropping=true
	if is_instance_valid(parachute):
		parachute.visible=true

func _choose_target() -> void:
	target=Vector3(randf_range(-220,220),0,randf_range(-220,220))
	wait_time=randf_range(4.0,10.0)

func _try_tag_player() -> void:
	if tag_cooldown>0 or not is_instance_valid(player_ref):
		return
	if global_position.distance_to(player_ref.global_position)<2.8 and player_ref.has_method("apply_tag"):
		tag_cooldown=3.0
		player_ref.apply_tag()

func _animate_character(delta: float) -> void:
	animation_clock += delta
	if not is_instance_valid(visual):
		return
	var moving := Vector2(velocity.x,velocity.z).length()>0.5
	var swing := sin(animation_clock*(10.0 if moving else 2.0))*(0.34 if moving else 0.025)
	for limb_name in ["Arm_L","Leg_R"]:
		var limb := visual.get_node_or_null(limb_name)
		if limb:
			limb.rotation.x = swing
	for limb_name in ["Arm_R","Leg_L"]:
		var limb := visual.get_node_or_null(limb_name)
		if limb:
			limb.rotation.x = -swing
