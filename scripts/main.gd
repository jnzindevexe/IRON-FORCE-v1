extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const HUD_SCRIPT = preload("res://scripts/mobile_hud.gd")
const BOT_SCRIPT = preload("res://scripts/bot_agent.gd")
const PICKUP_SCRIPT = preload("res://scripts/pickup.gd")
const INVENTORY_SCRIPT = preload("res://scripts/inventory.gd")
const MINIMAP_SCRIPT = preload("res://scripts/minimap.gd")

var player: CharacterBody3D
var hud: CanvasLayer
var inventory
var bots: Array[Node3D] = []
var phase_label: Label

func _ready() -> void:
	_build_environment()
	_build_world()
	_show_main_menu()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.7, 0.82)
	env.ambient_light_energy = 0.75
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.1
	add_child(sun)

func _build_world() -> void:
	_add_box("Terrain", Vector3(0, -0.6, 0), Vector3(120, 1.2, 120), Color(0.18, 0.3, 0.2))
	_add_box("Landing zone", Vector3(0, 0.03, 0), Vector3(22, 0.16, 22), Color(0.34, 0.38, 0.32))
	for i in range(12):
		var x := -38.0 + float(i % 6) * 15.0
		var z := -32.0 + float(i / 6) * 48.0
		_add_box("Building_%02d" % i, Vector3(x, 1.6, z), Vector3(8, 3.2, 9), Color(0.43, 0.44, 0.41))
		_add_box("Roof_%02d" % i, Vector3(x, 3.35, z), Vector3(8.4, 0.35, 9.4), Color(0.22, 0.27, 0.31))
	for i in range(40):
		var angle := TAU * float(i) / 40.0
		var radius := 34.0 + float(i % 4) * 3.0
		var tree := Node3D.new()
		tree.position = Vector3(cos(angle) * radius, 0, sin(angle) * radius)
		add_child(tree)
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.22
		trunk_mesh.bottom_radius = 0.32
		trunk_mesh.height = 2.2
		trunk.mesh = trunk_mesh
		trunk.position.y = 1.1
		var bark := StandardMaterial3D.new()
		bark.albedo_color = Color(0.25, 0.16, 0.1)
		trunk.material_override = bark
		tree.add_child(trunk)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.65
		crown_mesh.height = 3.3
		crown.mesh = crown_mesh
		crown.position.y = 2.8
		var leaves := StandardMaterial3D.new()
		leaves.albedo_color = Color(0.11, 0.27, 0.16)
		crown.material_override = leaves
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

func _show_main_menu() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MenuLayer"
	add_child(layer)
	var panel := _make_panel(layer, "IRON FORCE", "BATTLE ROYALE")
	_add_menu_button(panel, "JOGAR", func(): _show_lobby(layer))
	_add_menu_button(panel, "SOBRE O PROJETO", func(): _show_message(panel, "IRON FORCE • Projeto em desenvolvimento no Godot 4.\nVersão de fundação jogável."))
	_add_menu_button(panel, "SAIR", func(): get_tree().quit())

func _make_panel(layer: CanvasLayer, heading: String, subtitle: String) -> VBoxContainer:
	var background := ColorRect.new()
	background.color = Color(0.025, 0.045, 0.065, 0.94)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(background)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var panel := VBoxContainer.new()
	panel.custom_minimum_size = Vector2(360, 0)
	panel.add_theme_constant_override("separation", 14)
	center.add_child(panel)
	var title := Label.new()
	title.text = heading
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	panel.add_child(title)
	var sub := Label.new()
	sub.text = subtitle
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 17)
	panel.add_child(sub)
	return panel

func _add_menu_button(parent: VBoxContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(320, 54)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(action)
	parent.add_child(button)

func _show_lobby(old_layer: CanvasLayer) -> void:
	old_layer.queue_free()
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := _make_panel(layer, "SALA DE ESPERA", "IRON FORCE • PARTIDA SOLO")
	_add_menu_button(panel, "INICIAR PARTIDA", func(): _start_loading(layer))
	_add_menu_button(panel, "VOLTAR", func():
		layer.queue_free()
		_show_main_menu()
	)

func _start_loading(layer: CanvasLayer) -> void:
	layer.queue_free()
	var loading := CanvasLayer.new()
	add_child(loading)
	var panel := _make_panel(loading, "IRON FORCE", "PREPARANDO O CAMPO...")
	var progress := ProgressBar.new()
	progress.custom_minimum_size = Vector2(320, 28)
	progress.max_value = 100
	panel.add_child(progress)
	var status := Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(status)
	for i in range(1, 101):
		progress.value = i
		status.text = "CARREGANDO  %d%%" % i
		await get_tree().create_timer(0.045).timeout
	loading.queue_free()
	_start_match()

func _start_match() -> void:
	inventory = Node.new()
	inventory.set_script(INVENTORY_SCRIPT)
	inventory.name = "Inventory"
	add_child(inventory)

	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.name = "Player"
	player.position = Vector3(0, 1.2, 8)
	add_child(player)

	for i in range(49):
		var bot := CharacterBody3D.new()
		bot.set_script(BOT_SCRIPT)
		bot.name = "Participant_%02d" % (i + 2)
		var angle := TAU * float(i) / 49.0
		bot.position = Vector3(cos(angle) * (12.0 + float(i % 5) * 2.0), 1.0, sin(angle) * (12.0 + float(i % 5) * 2.0))
		add_child(bot)
		bots.append(bot)

	for i in range(18):
		var pickup := Area3D.new()
		pickup.set_script(PICKUP_SCRIPT)
		pickup.position = Vector3(randf_range(-25, 25), 0.65, randf_range(-25, 25))
		pickup.set("item_name", ["Kit médico", "Munição fictícia", "Colete", "Suprimento"][i % 4])
		add_child(pickup)

	hud = CanvasLayer.new()
	hud.name = "MobileHUD"
	hud.set_script(HUD_SCRIPT)
	hud.set("target_player", player)
	hud.set("inventory_node", inventory)
	hud.set("bot_nodes", bots)
	add_child(hud)

func _show_message(parent: VBoxContainer, message: String) -> void:
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)
