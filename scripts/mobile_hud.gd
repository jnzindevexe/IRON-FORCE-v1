extends CanvasLayer

var target_player: CharacterBody3D
var inventory_node: Node
var bot_nodes: Array = []
var main_controller: Node
var held := {}
var inventory_panel: PanelContainer
var inventory_label: Label
var status_label: Label
var minimap: Control
var toast_label: Label
var sound_enabled := true
var crouch_enabled := false

func _ready() -> void:
	_build_hud()

func _build_hud() -> void:
	var root:=Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_PASS
	add_child(root)
	var title:=Label.new()
	title.text="IRON FORCE  •  SOBREVIVÊNCIA"
	title.position=Vector2(18,12)
	title.add_theme_font_size_override("font_size",19)
	root.add_child(title)
	status_label=Label.new()
	status_label.position=Vector2(18,40)
	status_label.text="REGIÃO: CAMPO ABERTO  •  VIDAS: 3"
	root.add_child(status_label)
	minimap=Control.new()
	minimap.set_script(preload("res://scripts/minimap.gd"))
	minimap.set("player_node",target_player)
	minimap.set("bot_nodes",bot_nodes)
	minimap.set("main_controller",main_controller)
	minimap.anchor_left=1.0
	minimap.anchor_right=1.0
	minimap.offset_left=-168
	minimap.offset_right=-16
	minimap.offset_top=16
	minimap.offset_bottom=168
	root.add_child(minimap)
	var map_button:=Button.new()
	map_button.text="MAPA"
	map_button.size=Vector2(88,38)
	map_button.position=Vector2(get_viewport().get_visible_rect().size.x-108,180)
	root.add_child(map_button)
	map_button.pressed.connect(_toggle_map)
	_add_direction_button(root,"▲",Vector2(90,-178),"forward")
	_add_direction_button(root,"▼",Vector2(90,-62),"back")
	_add_direction_button(root,"◀",Vector2(32,-120),"left")
	_add_direction_button(root,"▶",Vector2(148,-120),"right")
	_add_action_button(root,"PULAR",Vector2(-126,-105),"jump")
	_add_action_button(root,"MARCAR",Vector2(-126,-174),"tag")
	_add_action_button(root,"KIT",Vector2(-126,-245),"med")
	_add_action_button(root,"AGACHAR",Vector2(-126,-316),"crouch")
	_add_top_action_button(root,"CHAT",Vector2(18,82),"chat")
	_add_top_action_button(root,"SOM",Vector2(18,126),"sound")
	_add_top_action_button(root,"TELA CHEIA",Vector2(18,170),"fullscreen")
	_add_sprint_button(root)
	_add_inventory_button(root)
	toast_label=Label.new()
	toast_label.position=Vector2(0,100)
	toast_label.anchor_left=0.5
	toast_label.anchor_right=0.5
	toast_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(toast_label)

func _process(_delta: float) -> void:
	if is_instance_valid(target_player) and is_instance_valid(status_label):
		var region: String="CAMPO ABERTO"
		if is_instance_valid(main_controller):
			region=str(main_controller.get("current_region"))
		status_label.text="REGIÃO: %s  •  VIDAS: %d  •  MARCAÇÕES: %d" % [region,int(target_player.get("lives")),int(main_controller.get("tagged_count"))]

func _add_direction_button(root: Control,caption: String,offset: Vector2,direction: String) -> void:
	var button:=Button.new()
	button.text=caption
	button.size=Vector2(54,54)
	button.position=Vector2(24,get_viewport().get_visible_rect().size.y)+offset
	root.add_child(button)
	button.button_down.connect(func(): held[direction]=true; _update_direction())
	button.button_up.connect(func(): held[direction]=false; _update_direction())

func _add_action_button(root: Control,caption: String,offset: Vector2,action: String) -> void:
	var button:=Button.new()
	button.text=caption
	button.size=Vector2(104,58)
	button.position=Vector2(get_viewport().get_visible_rect().size.x,get_viewport().get_visible_rect().size.y)+offset
	root.add_child(button)
	button.pressed.connect(func(): _perform_action(action))

func _add_top_action_button(root: Control,caption: String,at: Vector2,action: String) -> void:
	var button:=Button.new()
	button.text=caption
	button.size=Vector2(92,38)
	button.position=at
	root.add_child(button)
	button.pressed.connect(func(): _perform_action(action))

func _perform_action(action: String) -> void:
	if action=="jump" and is_instance_valid(target_player):
		target_player.request_mobile_jump()
	elif action=="tag" and is_instance_valid(main_controller):
		main_controller.request_player_tag()
	elif action=="med" and is_instance_valid(target_player):
		if target_player.use_medkit(): show_toast("Kit médico utilizado.")
		else: show_toast("Sem kit ou vidas completas.")
	elif action=="crouch" and is_instance_valid(target_player):
		crouch_enabled=not crouch_enabled
		target_player.set_crouched(crouch_enabled)
		show_toast("Postura baixa" if crouch_enabled else "Postura normal")
	elif action=="chat":
		show_toast("IRON FORCE: boa partida!")
	elif action=="sound":
		sound_enabled=not sound_enabled
		AudioServer.set_bus_mute(0,not sound_enabled)
		show_toast("Som ativado" if sound_enabled else "Som desativado")
	elif action=="fullscreen":
		var mode:=DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if mode==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _add_sprint_button(root: Control) -> void:
	var button:=Button.new()
	button.text="CORRER"
	button.size=Vector2(100,50)
	button.position=Vector2(get_viewport().get_visible_rect().size.x-125,get_viewport().get_visible_rect().size.y-178)
	root.add_child(button)
	button.button_down.connect(func():
		if is_instance_valid(target_player): target_player.set_mobile_sprint(true)
	)
	button.button_up.connect(func():
		if is_instance_valid(target_player): target_player.set_mobile_sprint(false)
	)

func _add_inventory_button(root: Control) -> void:
	var button:=Button.new()
	button.text="MOCHILA"
	button.size=Vector2(110,48)
	button.position=Vector2(get_viewport().get_visible_rect().size.x-135,get_viewport().get_visible_rect().size.y-65)
	root.add_child(button)
	button.pressed.connect(_toggle_inventory)
	inventory_panel=PanelContainer.new()
	inventory_panel.visible=false
	inventory_panel.size=Vector2(280,250)
	inventory_panel.position=Vector2(get_viewport().get_visible_rect().size.x-300,220)
	root.add_child(inventory_panel)
	var column:=VBoxContainer.new()
	inventory_panel.add_child(column)
	var heading:=Label.new()
	heading.text="MOCHILA  •  12 ESPAÇOS"
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	inventory_label=Label.new()
	inventory_label.text="Nenhum item coletado"
	inventory_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	column.add_child(inventory_label)
	var close:=Button.new()
	close.text="FECHAR"
	close.pressed.connect(func(): inventory_panel.visible=false)
	column.add_child(close)
	if inventory_node and inventory_node.has_signal("inventory_changed"):
		inventory_node.inventory_changed.connect(_refresh_inventory)

func _toggle_inventory() -> void:
	inventory_panel.visible=not inventory_panel.visible
	_refresh_inventory(inventory_node.get_items() if inventory_node else [])

func _refresh_inventory(items: Array) -> void:
	if not is_instance_valid(inventory_label): return
	inventory_label.text="Nenhum item coletado" if items.is_empty() else "\n".join(items)

func _toggle_map() -> void:
	if not is_instance_valid(minimap): return
	var expanded:=bool(minimap.get("expanded"))
	minimap.set("expanded",not expanded)
	if expanded:
		minimap.anchor_left=1.0
		minimap.anchor_right=1.0
		minimap.anchor_top=0.0
		minimap.anchor_bottom=0.0
		minimap.offset_left=-168
		minimap.offset_right=-16
		minimap.offset_top=16
		minimap.offset_bottom=168
	else:
		minimap.anchor_left=0.5
		minimap.anchor_right=0.5
		minimap.anchor_top=0.5
		minimap.anchor_bottom=0.5
		minimap.offset_left=-180
		minimap.offset_right=180
		minimap.offset_top=-180
		minimap.offset_bottom=180

func show_toast(message: String) -> void:
	if is_instance_valid(toast_label):
		toast_label.text=message
		await get_tree().create_timer(2.0).timeout
		if is_instance_valid(toast_label): toast_label.text=""

func _update_direction() -> void:
	if not is_instance_valid(target_player): return
	var direction:=Vector2.ZERO
	if held.get("left",false): direction.x-=1
	if held.get("right",false): direction.x+=1
	if held.get("forward",false): direction.y-=1
	if held.get("back",false): direction.y+=1
	target_player.set_mobile_direction(direction)
