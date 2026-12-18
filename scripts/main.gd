extends Node3D

const PLAYER_SCENE_SCRIPT = preload("res://scripts/player.gd")
const HUD_SCRIPT = preload("res://scripts/mobile_hud.gd")

func _ready() -> void:
	_build_environment()
	_build_world()
	var player := CharacterBody3D.new()
	player.set_script(PLAYER_SCENE_SCRIPT)
	player.name = "Player"
	player.position = Vector3(0, 1.5, 5)
	add_child(player)
	var hud := CanvasLayer.new()
	hud.name = "MobileHUD"
	hud.set_script(HUD_SCRIPT)
	hud.set("target_player", player)
	add_child(hud)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.7, 0.82)
	environment.ambient_light_energy = 0.7
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	add_child(sun)

func _build_world() -> void:
	_add_box("Ground", Vector3(0, -0.5, 0), Vector3(100, 1, 100), Color(0.19, 0.32, 0.22))
	_add_box("Central platform", Vector3(0, 0.02, 0), Vector3(18, 0.12, 18), Color(0.35, 0.39, 0.34))

	for i in range(8):
		var x := -32.0 + float(i) * 9.0
		_add_box("Building_%02d" % i, Vector3(x, 1.5, -20), Vector3(6, 3, 7), Color(0.42, 0.43, 0.4))
		_add_box("Roof_%02d" % i, Vector3(x, 3.25, -20), Vector3(6.5, 0.5, 7.5), Color(0.24, 0.28, 0.3))

	for i in range(24):
		var angle := TAU * float(i) / 24.0
		var radius := 27.0 + float(i % 3) * 3.0
		var tree := Node3D.new()
		tree.position = Vector3(cos(angle) * radius, 0, sin(angle) * radius)
		add_child(tree)
		var trunk := _make_box(Vector3(0, 1.1, 0), Vector3(0.55, 2.2, 0.55), Color(0.27, 0.17, 0.1))
		tree.add_child(trunk)
		var crown := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 1.7
		mesh.height = 3.4
		crown.mesh = mesh
		crown.position.y = 3.1
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.12, 0.29, 0.17)
		crown.material_override = material
		tree.add_child(crown)

func _add_box(label: String, at: Vector3, dimensions: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = at
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _make_box(at: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	instance.material_override = material
	return instance
