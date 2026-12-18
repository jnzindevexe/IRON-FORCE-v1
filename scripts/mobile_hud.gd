extends CanvasLayer

var target_player: CharacterBody3D
var _held := {}

func _ready() -> void:
	_build_hud()

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	var title := Label.new()
	title.text = "IRON FORCE  |  TESTE DE MOVIMENTO"
	title.position = Vector2(24, 20)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
	root.add_child(title)

	_add_hold_button(root, "▲", Vector2(104, -176), "move_forward")
	_add_hold_button(root, "▼", Vector2(104, -66), "move_back")
	_add_hold_button(root, "◀", Vector2(48, -120), "move_left")
	_add_hold_button(root, "▶", Vector2(160, -120), "move_right")
	_add_action_button(root, "PULAR", Vector2(-190, -100), "jump")
	_add_sprint_button(root, "CORRER", Vector2(-190, -174))

func _add_hold_button(root: Control, caption: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(54, 54)
	button.position = Vector2(24, 0) + offset
	button.position.y = get_viewport().get_visible_rect().size.y + offset.y
	button.add_theme_font_size_override("font_size", 22)
	button.modulate = Color(1, 1, 1, 0.78)
	root.add_child(button)
	button.button_down.connect(func(): _held[action] = true; _update_direction())
	button.button_up.connect(func(): _held[action] = false; _update_direction())

func _add_action_button(root: Control, caption: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(100, 58)
	button.position = Vector2(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y) + offset
	button.add_theme_font_size_override("font_size", 17)
	button.modulate = Color(1, 1, 1, 0.82)
	root.add_child(button)
	button.pressed.connect(func():
		if action == "jump" and is_instance_valid(target_player):
			target_player.request_mobile_jump()
	)

func _add_sprint_button(root: Control, caption: String, offset: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(100, 54)
	button.position = Vector2(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y) + offset
	button.add_theme_font_size_override("font_size", 16)
	root.add_child(button)
	button.button_down.connect(func():
		if is_instance_valid(target_player):
			target_player.set_mobile_sprint(true)
	)
	button.button_up.connect(func():
		if is_instance_valid(target_player):
			target_player.set_mobile_sprint(false)
	)

func _update_direction() -> void:
	if not is_instance_valid(target_player):
		return
	var direction := Vector2.ZERO
	if _held.get("move_left", false):
		direction.x -= 1
	if _held.get("move_right", false):
		direction.x += 1
	if _held.get("move_forward", false):
		direction.y -= 1
	if _held.get("move_back", false):
		direction.y += 1
	target_player.set_mobile_direction(direction)
