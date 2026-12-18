extends CharacterBody3D

@export var move_speed := 7.0
@export var sprint_speed := 10.0
@export var jump_velocity := 5.0
var mobile_direction := Vector2.ZERO
var mobile_sprint := false
var gravity := float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var camera_pivot: Node3D
var camera: Camera3D
var visual: Node3D
var parachute: MeshInstance3D
var dropping := true
var landed := false
var lives := 3
var tag_cooldown := 0.0
var crouched := false
var skin_color := Color("#34495e")
var look_sensitivity := 0.003

func _ready() -> void:
	_make_input_actions()
	_create_character()
	_create_camera()
	_create_parachute()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag or event is InputEventMouseMotion:
		var movement: Vector2 = event.relative
		camera_pivot.rotate_y(-movement.x*look_sensitivity)
		camera.rotation.x=clampf(camera.rotation.x-movement.y*look_sensitivity,-0.85,0.25)

func _physics_process(delta: float) -> void:
	if tag_cooldown > 0:
		tag_cooldown -= delta
	if dropping:
		velocity.y = -12.0
		velocity.x = mobile_direction.x * 3.0
		velocity.z = mobile_direction.y * 3.0
		if global_position.y <= 2.0:
			dropping = false
			landed = true
			parachute.visible = false
			velocity.y = 0
	else:
		if not is_on_floor():
			velocity.y -= gravity*delta
		var input_dir := Input.get_vector("move_left","move_right","move_forward","move_back")
		if mobile_direction.length()>0.08:
			input_dir = mobile_direction.normalized()
		var direction := Vector3(input_dir.x,0,input_dir.y)
		direction = camera_pivot.global_basis*direction
		direction.y = 0
		direction = direction.normalized()
		var speed := sprint_speed if mobile_sprint or Input.is_action_pressed("sprint") else move_speed
		if crouched:
			speed *= 0.48
		if direction.length()>0.05:
			velocity.x = direction.x*speed
			velocity.z = direction.z*speed
			visual.rotation.y = lerp_angle(visual.rotation.y,atan2(direction.x,direction.z),delta*9.0)
		else:
			velocity.x = move_toward(velocity.x,0,move_speed*5.0*delta)
			velocity.z = move_toward(velocity.z,0,move_speed*5.0*delta)
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = jump_velocity
	move_and_slide()

func begin_landing() -> void:
	if not dropping:
		return
	dropping = true
	if is_instance_valid(parachute):
		parachute.visible = true

func set_mobile_direction(value: Vector2) -> void:
	mobile_direction = value

func request_mobile_jump() -> void:
	if dropping:
		begin_landing()
	elif is_on_floor():
		velocity.y = jump_velocity

func set_mobile_sprint(value: bool) -> void:
	mobile_sprint = value

func set_crouched(value: bool) -> void:
	crouched = value

func apply_tag() -> void:
	if tag_cooldown > 0:
		return
	tag_cooldown = 1.2
	var controller := get_parent()
	if controller and controller.has_method("on_player_tagged"):
		controller.on_player_tagged()

func _create_character() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	visual = Node3D.new()
	visual.position.y = 0.9
	add_child(visual)
	var torso := MeshInstance3D.new()
	var body := CapsuleMesh.new()
	body.radius = 0.4
	body.height = 1.2
	torso.mesh = body
	torso.position.y = 0.05
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = skin_color
	torso.material_override = cloth
	visual.add_child(torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head.mesh = head_mesh
	head.position.y = 0.86
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("#c99472")
	head.material_override = skin
	visual.add_child(head)
	var pack := MeshInstance3D.new()
	var pack_mesh := BoxMesh.new()
	pack_mesh.size = Vector3(0.55,0.62,0.25)
	pack.mesh = pack_mesh
	pack.position = Vector3(0,0.12,-0.3)
	var pack_mat := StandardMaterial3D.new()
	pack_mat.albedo_color = Color("#4d5947")
	pack.material_override = pack_mat
	visual.add_child(pack)

func use_medkit() -> bool:
	if lives>=3:
		return false
	var controller := get_parent()
	var inv := controller.get_node_or_null("Inventory") if controller else null
	if inv and inv.remove_item_by_name("Kit médico"):
		lives = mini(3,lives+1)
		return true
	return false

func _create_parachute() -> void:
	parachute = MeshInstance3D.new()
	var dome := SphereMesh.new()
	dome.radius = 3.0
	dome.height = 1.7
	parachute.mesh = dome
	parachute.position = Vector3(0,4.4,0)
	parachute.scale = Vector3(1.0,0.45,1.0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#e7b33e")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	parachute.material_override = material
	add_child(parachute)

func _create_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0,1.5,0)
	add_child(camera_pivot)
	var spring := SpringArm3D.new()
	spring.spring_length = 6.0
	spring.margin = 0.25
	camera_pivot.add_child(spring)
	camera = Camera3D.new()
	camera.rotation_degrees.x = -12
	spring.add_child(camera)
	camera.current = true

func _make_input_actions() -> void:
	_add_key_action("move_left",KEY_A)
	_add_key_action("move_right",KEY_D)
	_add_key_action("move_forward",KEY_W)
	_add_key_action("move_back",KEY_S)
	_add_key_action("jump",KEY_SPACE)
	_add_key_action("sprint",KEY_SHIFT)

func _add_key_action(action_name: String,keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	var found := false
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventKey and existing.physical_keycode==keycode:
			found = true
	if not found:
		InputMap.action_add_event(action_name,event)
