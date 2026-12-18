extends CharacterBody3D

@export var walk_speed := 2.2
var gravity := float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var target := Vector3.ZERO
var wait_time := 0.0
var body_mesh: MeshInstance3D

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.7
	collision.shape = capsule
	collision.position.y = 0.85
	add_child(collision)
	body_mesh = MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.36
	mesh.height = 1.65
	body_mesh.mesh = mesh
	body_mesh.position.y = 0.85
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.55, 0.28, 0.16)
	body_mesh.material_override = material
	add_child(body_mesh)
	_choose_target()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	wait_time -= delta
	var flat_target := Vector3(target.x, global_position.y, target.z)
	var direction := flat_target - global_position
	if direction.length() < 1.4 or wait_time <= 0.0:
		_choose_target()
		direction = target - global_position
	direction.y = 0
	if direction.length() > 0.2:
		direction = direction.normalized()
		velocity.x = direction.x * walk_speed
		velocity.z = direction.z * walk_speed
		body_mesh.rotation.y = atan2(direction.x, direction.z)
	else:
		velocity.x = move_toward(velocity.x, 0, walk_speed * delta * 3.0)
		velocity.z = move_toward(velocity.z, 0, walk_speed * delta * 3.0)
	move_and_slide()

func _choose_target() -> void:
	target = Vector3(randf_range(-45, 45), 0, randf_range(-45, 45))
	wait_time = randf_range(5.0, 12.0)
