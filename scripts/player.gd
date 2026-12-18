extends CharacterBody3D

@export var move_speed: float = 6.0
@export var sprint_speed: float = 9.0
@export var jump_velocity: float = 5.0
@export var mouse_sensitivity: float = 0.003

var mobile_direction := Vector2.ZERO
var mobile_sprint := false
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pivot: Node3D
var camera: Camera3D
var visual: MeshInstance3D

func _ready() -> void:
	_make_input_actions()
	_create_character()
	_create_camera()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if mobile_direction.length() > 0.08:
		input_dir = mobile_direction.normalized()

	var direction := Vector3(input_dir.x, 0, input_dir.y)
	direction = camera_pivot.global_basis * direction
	direction.y = 0
	direction = direction.normalized()

	var speed := sprint_speed if mobile_sprint or Input.is_action_pressed("sprint") else move_speed
	if direction.length() > 0.05:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(direction.x, direction.z), delta * 10.0)
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0, move_speed * 5.0 * delta)

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	move_and_slide()

func set_mobile_direction(value: Vector2) -> void:
	mobile_direction = value

func request_mobile_jump() -> void:
	if is_on_floor():
		velocity.y = jump_velocity

func set_mobile_sprint(value: bool) -> void:
	mobile_sprint = value

func _create_character() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	visual = MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.4
	body_mesh.height = 1.75
	visual.mesh = body_mesh
	visual.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.38, 0.62)
	visual.material_override = material
	add_child(visual)

func _create_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)
	var spring := SpringArm3D.new()
	spring.spring_length = 5.5
	spring.margin = 0.2
	camera_pivot.add_child(spring)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0, 0)
	camera.rotation_degrees.x = -10
	spring.add_child(camera)
	camera.current = true

func _make_input_actions() -> void:
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("sprint", KEY_SHIFT)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	if not InputMap.action_get_events(action_name).any(func(existing): return existing is InputEventKey and existing.physical_keycode == keycode):
		InputMap.action_add_event(action_name, event)
