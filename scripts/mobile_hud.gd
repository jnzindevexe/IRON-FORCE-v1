extends CanvasLayer

var target_player: CharacterBody3D
var inventory_node: Node
var bot_nodes: Array = []
var held := {}
var inventory_label: Label
var inventory_panel: PanelContainer

func _ready() -> void:
	_build_hud()

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	var title := Label.new()
	title.text = "IRON FORCE  •  SOBREVIVÊNCIA"
	title.position = Vector2(22, 16)
	title.add_theme_font_size_override("font_size", 20)
	root.add_child(title)

	var map := Control.new()
	map.set_script(preload("res://scripts/minimap.gd"))
	map.set("player_node", target_player)
	map.set("bot_nodes", bot_nodes)
	map.anchor_left = 1.0
	map.anchor_top = 0.0
	map.anchor_right = 1.0
	map.anchor_bottom = 0.0
	map.offset_left = -160
	map.offset_top = 18
	map.offset_right = -18
	map.offset_bottom = 160
	root.add_child(map)

	_add_direction_button(root, "▲", Vector2(92, -178), "forward")
	_add_direction_button(root, "▼", Vector2(92, -62), "back")
	_add_direction_button(root, "◀", Vector2(34, -120), "left")
	_add_direction_button(root, "▶", Vector2(150, -120), "right")
	_add_action_button(root, "PULAR", Vector2(-125, -105), "jump")
	_add_inventory_button(root)
	_add_sprint_button(root)

func _add_direction_button(root: Control, caption: String, offset: Vector2, direction: String) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(54, 54)
	button.position = Vector2(24, get_viewport().get_visible_rect().size.y) + offset
	button.add_theme_font_size_override("font_size", 22)
	button.modulate = Color(1, 1, 1, 0.82)
	root.add_child(button)
	button.button_down.connect(func(): held[direction] = true; _update_direction())
	button.button_up.connect(func(): held[direction] = false; _update_direction())

func _add_action_button(root: Control, caption: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(100, 58)
	button.position = Vector2(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y) + offset
	button.add_theme_font_size_override("font_size", 16)
	root.add_child(button)
	button.pressed.connect(func():
		if action == "jump" and is_instance_valid(target_player):
			target_player.request_mobile_jump()
	)

func _add_sprint_button(root: Control) -> void:
	var button := Button.new()
	button.text = "CORRER"
	button.size = Vector2(100, 52)
	button.position = Vector2(get_viewport().get_visible_rect().size.x - 125, get_viewport().get_visible_rect().size.y - 178)
	root.add_child(button)
	button.button_down.connect(func():
		if is_instance_valid(target_player):
			target_player.set_mobile_sprint(true)
	)
	button.button_up.connect(func():
		if is_instance_valid(target_player):
			target_player.set_mobile_sprint(false)
	)

func _add_inventory_button(root: Control) -> void:
	var button := Button.new()
	button.text = "MOCHILA"
	button.size = Vector2(110, 48)
	button.position = Vector2(get_viewport().get_visible_rect().size.x - 135, get_viewport().get_visible_rect().size.y - 65)
	root.add_child(button)
	button.pressed.connect(_toggle_inventory)

	inventory_panel = PanelContainer.new()
	inventory_panel.visible = false
	inventory_panel.size = Vector2(280, 250)
	inventory_panel.position = Vector2(get_viewport().get_visible_rect().size.x - 300, 190)
	root.add_child(inventory_panel)
	var column := VBoxContainer.new()
	inventory_panel.add_child(column)
	var heading := Label.new()
	heading.text = "MOCHILA  •  12 ESPAÇOS"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	inventory_label = Label.new()
	inventory_label.text = "Nenhum item coletado"
	inventory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(inventory_label)
	var close := Button.new()
	close.text = "FECHAR"
	close.pressed.connect(func(): inventory_panel.visible = false)
	column.add_child(close)
	if inventory_node and inventory_node.has_signal("inventory_changed"):
		inventory_node.inventory_changed.connect(_refresh_inventory)

func _toggle_inventory() -> void:
	inventory_panel.visible = not inventory_panel.visible
	_refresh_inventory(inventory_node.get_items() if inventory_node else [])

func _refresh_inventory(items: Array) -> void:
	if not is_instance_valid(inventory_label):
		return
	if items.is_empty():
		inventory_label.text = "Nenhum item coletado"
	else:
		inventory_label.text = ""
		for i in range(items.size()):
			inventory_label.text += "%d. %s\n" % [i + 1, items[i]]

func _update_direction() -> void:
	if not is_instance_valid(target_player):
		return
	var direction := Vector2.ZERO
	if held.get("left", false):
		direction.x -= 1
	if held.get("right", false):
		direction.x += 1
	if held.get("forward", false):
		direction.y -= 1
	if held.get("back", false):
		direction.y += 1
	target_player.set_mobile_direction(direction)
