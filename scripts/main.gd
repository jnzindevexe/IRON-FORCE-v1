extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const HUD_SCRIPT = preload("res://scripts/mobile_hud.gd")
const BOT_SCRIPT = preload("res://scripts/bot_agent.gd")
const INVENTORY_SCRIPT = preload("res://scripts/inventory.gd")

const REGIONS = [
	{"name":"VILA CENTRAL","pos":Vector2(-35,-25),"color":Color("#c7a77b"),"houses":9},
	{"name":"PORTO VELHO","pos":Vector2(145,65),"color":Color("#8cabb4"),"houses":7},
	{"name":"VALE VERDE","pos":Vector2(-145,85),"color":Color("#6f9b67"),"houses":8},
	{"name":"PEDRA ALTA","pos":Vector2(-105,-125),"color":Color("#9b9994"),"houses":6},
	{"name":"NOVA ESPERANÇA","pos":Vector2(55,-145),"color":Color("#c7b18a"),"houses":8},
	{"name":"DISTRITO FERRO","pos":Vector2(125,-35),"color":Color("#777f86"),"houses":10}
]
const SKINS = [
	{"name":"Operador Padrão","price":0,"color":Color("#34495e")},
	{"name":"Sombra Cósmica","price":500,"color":Color("#6842a5")},
	{"name":"Ouro Imperial","price":900,"color":Color("#c69a28")}
]
const SUPPLIES = ["Kit médico","Colete","Mochila","Bebida energética","Suprimento"]

var save := {"coins":1000,"games":0,"tags":0,"wins":0,"skin":0,"owned_skins":[0],"ranked":false,"chests":3,"nickname":"Jogador","pass":0,"daily_claim":""}
var player: CharacterBody3D
var bots: Array[Node3D] = []
var pickups: Array[Area3D] = []
var inventory: Node
var hud: CanvasLayer
var menu_layer: CanvasLayer
var loading_layer: CanvasLayer
var plane: Node3D
var safe_ring: MeshInstance3D
var match_running := false
var match_time := 0.0
var drop_timer := 0.0
var zone_timer := 0.0
var zone_radius := 270.0
var tagged_count := 0
var match_start_count := 50
var current_region := "VILA CENTRAL"
var world_built := false
var world_nodes: Array[Node] = []

func _ready() -> void:
	_load_save()
	_build_environment()
	_build_world()
	_show_main_menu()

func _process(delta: float) -> void:
	if not match_running:
		return
	match_time += delta
	drop_timer += delta
	zone_timer += delta
	if drop_timer <= 5.0 and is_instance_valid(plane):
		var flight_x := lerpf(-230.0,230.0,clampf(drop_timer/5.0,0.0,1.0))
		plane.position.x = flight_x
		if is_instance_valid(player): player.position.x = flight_x
		for bot in bots:
			if is_instance_valid(bot): bot.position.x = flight_x + float(bot.get("plane_offset"))
	if drop_timer > 5.0:
		if is_instance_valid(player) and player.has_method("begin_landing"):
			player.begin_landing()
		for bot in bots:
			if is_instance_valid(bot) and bot.has_method("begin_landing"):
				bot.begin_landing()
		if is_instance_valid(plane):
			plane.queue_free()
			plane = null
		drop_timer = -999.0
	if zone_timer >= 1.0:
		zone_timer = 0.0
		zone_radius = maxf(72.0, 270.0 - match_time * 0.62)
		_update_safe_ring()
		_apply_zone_rules()
	_update_region_label()

func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://iron_force.cfg") == OK:
		for key in save.keys():
			var value = cfg.get_value("profile", key, save[key])
			save[key] = value

func _save() -> void:
	var cfg := ConfigFile.new()
	for key in save.keys():
		cfg.set_value("profile", key, save[key])
	cfg.save("user://iron_force.cfg")

func _build_environment() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#3778a8")
	sky_mat.sky_horizon_color = Color("#c4d9e5")
	sky_mat.ground_bottom_color = Color("#263c32")
	sky_mat.ground_horizon_color = Color("#9caa9b")
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b8c7d2")
	env.ambient_light_energy = 0.8
	env_node.environment = env
	add_child(env_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-32,0)
	sun.light_energy = 1.25
	sun.shadow_enabled = int(save.get("quality",1))>0
	add_child(sun)

func _build_world() -> void:
	if world_built:
		return
	world_built = true
	_add_box("Ilha_IRON_FORCE", Vector3(0,-1.2,0), Vector3(540,2,540), Color("#56764b"), true)
	_add_box("Rio_Azul", Vector3(15,-0.12,45), Vector3(540,0.08,13), Color("#367f9c"), false)
	_add_box("Estrada_Norte", Vector3(0,-0.08,-8), Vector3(490,0.08,7), Color("#77766e"), false)
	_add_box("Estrada_Leste", Vector3(18,-0.07,0), Vector3(7,0.08,470), Color("#77766e"), false)
	for region in REGIONS:
		_build_region(region)
	_build_bridges()
	_build_forest()
	_build_safe_ring()

func _build_region(region: Dictionary) -> void:
	var center: Vector2 = region.pos
	var marker := Label3D.new()
	marker.text = region.name
	marker.position = Vector3(center.x, 1.0, center.y)
	marker.font_size = 48
	marker.modulate = Color("#fff0c4")
	marker.outline_size = 10
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(marker)
	for i in range(int(region.houses)):
		var angle := TAU * float(i) / float(region.houses)
		var radius := 17.0 + float(i % 3) * 7.0
		var x := center.x + cos(angle) * radius
		var z := center.y + sin(angle) * radius
		var w := randf_range(7.0,11.0)
		var d := randf_range(7.0,10.0)
		var body_color: Color = region.color
		_add_building("Casa_%s_%02d" % [region.name,i],Vector3(x,1.7,z),Vector3(w,3.4,d),body_color)
		_add_box("Telhado_%s_%02d" % [region.name,i],Vector3(x,3.55,z),Vector3(w+0.7,0.35,d+0.7),Color("#765044"),false)

func _build_bridges() -> void:
	for z in [-15.0, 100.0]:
		_add_box("Ponte",Vector3(15,0.2,z),Vector3(20,0.45,11),Color("#8a7254"),false)
		for side in [-1.0,1.0]:
			_add_box("Guarda_Ponte",Vector3(15+side*9,0.75,z),Vector3(0.35,1.1,11),Color("#574b3b"),false)

func _build_forest() -> void:
	var tree_counts := [110,180,260]
	var tree_count: int = tree_counts[clampi(int(save.get("quality",1)),0,2)]
	for i in range(tree_count):
		var angle := randf() * TAU
		var radius := randf_range(90.0,255.0)
		var x := cos(angle)*radius
		var z := sin(angle)*radius
		if _near_region(x,z,32.0) or absf(z-45.0)<12.0 or absf(x-18.0)<10.0:
			continue
		var tree := Node3D.new()
		tree.position = Vector3(x,0,z)
		add_child(tree)
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.18
		trunk_mesh.bottom_radius = 0.3
		trunk_mesh.height = randf_range(2.0,3.0)
		trunk.mesh = trunk_mesh
		trunk.position.y = trunk_mesh.height*0.5
		var bark := StandardMaterial3D.new()
		bark.albedo_color = Color("#594331")
		trunk.material_override = bark
		tree.add_child(trunk)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = randf_range(1.3,2.1)
		crown_mesh.height = crown_mesh.radius*2.0
		crown.mesh = crown_mesh
		crown.position.y = trunk_mesh.height+0.65
		var leaves := StandardMaterial3D.new()
		leaves.albedo_color = Color("#285638")
		crown.material_override = leaves
		tree.add_child(crown)

func _near_region(x: float,z: float,radius: float) -> bool:
	for region in REGIONS:
		if Vector2(x,z).distance_to(region.pos) < radius:
			return true
	return false

func _build_safe_ring() -> void:
	safe_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.35
	torus.outer_radius = 0.65
	torus.rings = 8
	torus.ring_segments = 96
	safe_ring.mesh = torus
	safe_ring.rotation_degrees.x = 90
	safe_ring.position.y = 0.18
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#ffd34e")
	material.emission_enabled = true
	material.emission = Color("#ffb52e")
	safe_ring.material_override = material
	safe_ring.visible = false
	add_child(safe_ring)
	_update_safe_ring()

func _update_safe_ring() -> void:
	if is_instance_valid(safe_ring):
		safe_ring.scale = Vector3(zone_radius,1,zone_radius)

func _add_box(label: String, at: Vector3, dimensions: Vector3, color: Color, collision := false) -> void:
	var root: Node3D
	if collision:
		root = StaticBody3D.new()
	else:
		root = Node3D.new()
	root.name = label
	root.position = at
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh_instance.material_override = material
	root.add_child(mesh_instance)
	if collision:
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = dimensions
		shape.shape = box_shape
		root.add_child(shape)
	add_child(root)

func _add_building(label: String, at: Vector3, dimensions: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = at
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _clear_menu() -> void:
	if is_instance_valid(menu_layer):
		menu_layer.queue_free()
	menu_layer = CanvasLayer.new()
	menu_layer.name = "MenuLayer"
	add_child(menu_layer)

func _make_screen(title_text: String, subtitle: String) -> VBoxContainer:
	_clear_menu()
	var background := ColorRect.new()
	background.color = Color(0.025,0.035,0.065,0.93)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(background)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(center)
	var panel := VBoxContainer.new()
	panel.custom_minimum_size = Vector2(350,0)
	panel.add_theme_constant_override("separation",9)
	center.add_child(panel)
	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",34)
	panel.add_child(title)
	var sub := Label.new()
	sub.text = subtitle
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(sub)
	return panel

func _add_button(parent: VBoxContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(320,44)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(action)
	parent.add_child(button)

func _show_main_menu() -> void:
	var panel := _make_screen("IRON FORCE","BATTLE ROYALE • 50 PARTICIPANTES")
	_add_button(panel,"ENTRAR NO LOBBY",_show_lobby)
	_add_button(panel,"PERFIL",func(): _show_profile())
	_add_button(panel,"CONFIGURAÇÕES",func(): _show_settings())
	_add_button(panel,"SOBRE",func(): _show_info())

func _show_lobby() -> void:
	var panel := _make_screen("SALA DE ESPERA","Olá, %s  •  Nível %d" % [save.nickname,1+int(save.games/3)])
	_add_button(panel,"⚡ DECOLAR — PARTIDA SOLO",func(): _start_loading())
	_add_button(panel,"MODO RANQUEADO: %s" % ("ATIVADO" if bool(save.ranked) else "DESATIVADO"),func(): _toggle_ranked())
	_add_button(panel,"LOJA DE VISUAIS",func(): _show_shop())
	_add_button(panel,"MISSÕES",func(): _show_missions())
	_add_button(panel,"EVENTOS E BÔNUS DIÁRIO",func(): _show_events())
	_add_button(panel,"COFRE — %d CAIXAS" % save.chests,func(): _show_chest())
	_add_button(panel,"PASSE BOOYAH",func(): _show_pass())
	_add_button(panel,"AMIGOS",func(): _show_friends())
	_add_button(panel,"PERFIL / ESTATÍSTICAS",func(): _show_profile())
	_add_button(panel,"CONFIGURAÇÕES",func(): _show_settings())
	_add_button(panel,"VOLTAR AO MENU",func(): _show_main_menu())

func _toggle_ranked() -> void:
	save.ranked = not bool(save.ranked)
	_save()
	_show_lobby()

func _show_info() -> void:
	var panel := _make_screen("IRON FORCE","Projeto nativo Godot 4 para Android. O mapa é composto por seis regiões, áreas de exploração, pontes, construções, floresta e zona segura. A disputa foi adaptada para um sistema esportivo de marcação, sem armas.")
	_add_button(panel,"VOLTAR",func(): _show_main_menu())

func _show_profile() -> void:
	var panel := _make_screen("PERFIL","Apelido: %s\nMoedas: %d\nPartidas: %d\nMarcações: %d\nVitórias: %d" % [save.nickname,save.coins,save.games,save.tags,save.wins])
	var nickname := LineEdit.new()
	nickname.text = str(save.nickname)
	nickname.max_length = 12
	nickname.placeholder_text = "Seu apelido"
	panel.add_child(nickname)
	_add_button(panel,"SALVAR APELIDO",func():
		save.nickname = nickname.text.strip_edges()
		if save.nickname.is_empty():
			save.nickname = "Jogador"
		_save()
		_show_profile()
	)
	_add_button(panel,"VOLTAR AO LOBBY",func(): _show_lobby())

func _show_shop() -> void:
	var panel := _make_screen("LOJA DE VISUAIS","Moedas disponíveis: %d" % save.coins)
	for i in range(SKINS.size()):
		var skin: Dictionary = SKINS[i]
		var owned: bool = save.owned_skins.has(i)
		var caption := "%s — %s" % [skin.name, "EQUIPADO" if int(save.skin)==i else ("EQUIPAR" if owned else "%d moedas" % skin.price)]
		_add_button(panel,caption,func(): _purchase_skin(i))
	_add_button(panel,"VOLTAR",func(): _show_lobby())

func _purchase_skin(index: int) -> void:
	if save.owned_skins.has(index):
		save.skin = index
	elif int(save.coins) >= int(SKINS[index].price):
		save.coins = int(save.coins)-int(SKINS[index].price)
		save.owned_skins.append(index)
		save.skin = index
	else:
		_show_notice("Moedas insuficientes.")
		return
	_save()
	_show_shop()

func _show_missions() -> void:
	var panel := _make_screen("MISSÕES","Jogue partidas e complete objetivos para avançar.")
	var missions := [
		"Jogar 3 partidas: %d/3" % mini(int(save.games),3),
		"Marcar 10 participantes: %d/10" % mini(int(save.tags),10),
		"Vencer 1 partida: %d/1" % mini(int(save.wins),1)
	]
	for mission in missions:
		var label := Label.new()
		label.text = "• "+mission
		panel.add_child(label)
	_add_button(panel,"VOLTAR",func(): _show_lobby())

func _show_events() -> void:
	var panel := _make_screen("EVENTOS","Bônus diário de 200 moedas. A ranqueada concede bônus de moedas ao final da partida.")
	var today := Time.get_date_string_from_system()
	_add_button(panel,"RESGATAR +200 MOEDAS",func():
		if str(save.daily_claim)==today:
			_show_notice("Bônus diário já resgatado.")
		else:
			save.daily_claim = today
			save.coins = int(save.coins)+200
			_save()
			_show_events()
	)
	_add_button(panel,"VOLTAR",func(): _show_lobby())

func _show_chest() -> void:
	var panel := _make_screen("COFRE","Caixas disponíveis: %d" % save.chests)
	_add_button(panel,"ABRIR CAIXA",func():
		if int(save.chests)<=0:
			_show_notice("Sem caixas. Jogue partidas para ganhar.")
		else:
			save.chests = int(save.chests)-1
			var reward: int = [50,100,150,250,400].pick_random()
			save.coins = int(save.coins)+reward
			_save()
			_show_notice("Você recebeu %d moedas!" % reward)
			_show_chest()
	)
	_add_button(panel,"VOLTAR",func(): _show_lobby())

func _show_pass() -> void:
	var xp := int(save.games)*5+int(save.tags)
	var panel := _make_screen("PASSE BOOYAH","XP acumulado: %d • 5 XP por partida e 1 XP por marcação." % xp)
	for level in range(1,7):
		if int(save["pass"])>=level:
			_add_button(panel,"NÍVEL %d — RESGATADO" % level,func(): _show_pass())
		elif xp>=level*10 and int(save["pass"])==level-1:
			_add_button(panel,"RESGATAR NÍVEL %d — +150 MOEDAS" % level,func():
				save["pass"] = level
				save.coins = int(save.coins)+150
				_save()
				_show_pass()
			)
		else:
			_add_button(panel,"NÍVEL %d — %d XP" % [level,level*10],func(): _show_pass())
	_add_button(panel,"VOLTAR",func(): _show_lobby())

func _show_friends() -> void:
	var panel := _make_screen("AMIGOS","Lista local de participantes controlados pela IA. Esta versão não possui servidor online.")
	for friend in ["Lobo","Raio","Sombra","Falcão","Tigre","Nina"]:
		var label := Label.new()
		label.text = "●  "+friend+"  •  BOT"
		panel.add_child(label)
	_add_button(panel,"VOLTAR",func(): _show_lobby())

func _show_settings() -> void:
	var panel := _make_screen("CONFIGURAÇÕES","Ajustes locais do jogo.")
	_add_button(panel,"ALTERNAR TELA CHEIA",func():
		var mode := DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if mode==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
	)
	var quality := OptionButton.new()
	quality.add_item("Gráficos baixos")
	quality.add_item("Gráficos médios")
	quality.add_item("Gráficos altos")
	quality.select(int(save.get("quality",1)))
	panel.add_child(quality)
	quality.item_selected.connect(func(index):
		save.quality=index
		_save()
	)
	var sensitivity := HSlider.new()
	sensitivity.min_value = 0.5
	sensitivity.max_value = 2.0
	sensitivity.step = 0.1
	sensitivity.value = float(save.get("sensitivity",1.0))
	panel.add_child(sensitivity)
	sensitivity.value_changed.connect(func(value):
		save.sensitivity=value
		_save()
	)
	_add_button(panel,"VOLTAR",func(): _show_lobby())

func _show_notice(message: String) -> void:
	var panel := _make_screen("IRON FORCE",message)
	_add_button(panel,"CONTINUAR",func(): _show_lobby())

func _start_loading() -> void:
	var panel := _make_screen("IRON FORCE","PREPARANDO A PARTIDA...")
	loading_layer = menu_layer
	var bar := ProgressBar.new()
	bar.max_value = 100
	bar.custom_minimum_size = Vector2(300,24)
	panel.add_child(bar)
	var status := Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(status)
	for i in range(1,101):
		bar.value = i
		status.text = "CARREGANDO %d%%" % i
		await get_tree().create_timer(0.05).timeout
	loading_layer.queue_free()
	_start_match()

func _start_match() -> void:
	_clear_match_nodes()
	match_running = true
	match_time = 0.0
	drop_timer = 0.0
	zone_timer = 0.0
	zone_radius = 270.0
	tagged_count = 0
	inventory = Node.new()
	inventory.name = "Inventory"
	inventory.set_script(INVENTORY_SCRIPT)
	add_child(inventory)
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.set("skin_color",SKINS[int(save.skin)].color)
	player.set("look_sensitivity",0.003*float(save.get("sensitivity",1.0)))
	player.position = Vector3(-230,150,randf_range(-100,100))
	add_child(player)
	safe_ring.visible = true
	for i in range(49):
		var bot := CharacterBody3D.new()
		bot.name = "Participante_%02d" % (i+2)
		bot.set_script(BOT_SCRIPT)
		bot.position = Vector3(-230+randf_range(-5,5),150+randf_range(-2,2),randf_range(-100,100))
		bot.set("player_ref",player)
		bot.set("bot_index",i)
		bot.set("plane_offset",randf_range(-5.0,5.0))
		add_child(bot)
		bots.append(bot)
	for i in range(72):
		_spawn_pickup()
	plane = _make_airplane()
	hud = CanvasLayer.new()
	hud.name = "MobileHUD"
	hud.set_script(HUD_SCRIPT)
	hud.set("target_player",player)
	hud.set("inventory_node",inventory)
	hud.set("bot_nodes",bots)
	hud.set("main_controller",self)
	add_child(hud)
	_update_safe_ring()

func _make_airplane() -> Node3D:
	var root := Node3D.new()
	root.name = "Aircraft"
	root.position = Vector3(-230,150,0)
	add_child(root)
	_add_aircraft_part(root,Vector3(0,0,0),Vector3(3,2,22),Color("#46534d"))
	_add_aircraft_part(root,Vector3(0,0,1),Vector3(30,0.5,4),Color("#647267"))
	_add_aircraft_part(root,Vector3(0,0,-10),Vector3(10,0.4,2),Color("#647267"))
	return root

func _add_aircraft_part(parent: Node3D, at: Vector3, dimensions: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	mesh.position = at
	parent.add_child(mesh)

func _spawn_pickup() -> void:
	var pickup := Area3D.new()
	pickup.set_script(preload("res://scripts/pickup.gd"))
	var x := randf_range(-220,220)
	var z := randf_range(-220,220)
	pickup.position = Vector3(x,0.8,z)
	pickup.set("item_name",SUPPLIES.pick_random())
	add_child(pickup)
	pickups.append(pickup)

func request_player_tag() -> void:
	if not match_running or not is_instance_valid(player):
		return
	var candidates := bots.filter(func(bot): return is_instance_valid(bot) and not bot.get("tagged_out"))
	candidates.sort_custom(func(a,b): return a.global_position.distance_to(player.global_position) < b.global_position.distance_to(player.global_position))
	if not candidates.is_empty() and player.global_position.distance_to(candidates[0].global_position) <= 5.0:
		candidates[0].set("tagged_out",true)
		candidates[0].queue_free()
		tagged_count += 1
		save.tags = int(save.tags)+1
		_save()
		_check_match_end()
	elif hud and hud.has_method("show_toast"):
		hud.show_toast("Aproxime-se de um participante para marcar.")

func on_bot_tagged(bot: Node) -> void:
	tagged_count += 1
	_check_match_end()

func on_player_tagged() -> void:
	if not match_running or not is_instance_valid(player):
		return
	player.set("lives",int(player.get("lives"))-1)
	if int(player.get("lives"))<=0:
		_end_match(false)

func _apply_zone_rules() -> void:
	if not match_running:
		return
	if is_instance_valid(player) and Vector2(player.global_position.x,player.global_position.z).length()>zone_radius:
		on_player_tagged()
	for bot in bots:
		if is_instance_valid(bot) and Vector2(bot.global_position.x,bot.global_position.z).length()>zone_radius:
			bot.set("outside_zone_time",float(bot.get("outside_zone_time"))+1.0)
			if float(bot.get("outside_zone_time"))>12.0:
				bot.set("tagged_out",true)
				bot.queue_free()
				tagged_count += 1
		elif is_instance_valid(bot):
			bot.set("outside_zone_time",0.0)
	_check_match_end()

func _check_match_end() -> void:
	var remaining := 0
	for bot in bots:
		if is_instance_valid(bot) and not bool(bot.get("tagged_out")):
			remaining += 1
	if remaining==0 and match_running:
		_end_match(true)

func _end_match(won: bool) -> void:
	if not match_running:
		return
	match_running = false
	if is_instance_valid(safe_ring): safe_ring.visible = false
	var reward := 300 if won else 50
	if bool(save.ranked):
		reward = int(reward*1.5)
	save.coins = int(save.coins)+reward
	save.games = int(save.games)+1
	if won:
		save.wins = int(save.wins)+1
	save.chests = int(save.chests)+(3 if won else 1)
	_save()
	if is_instance_valid(hud):
		hud.queue_free()
	var panel := _make_screen("VITÓRIA!" if won else "FIM DE PARTIDA","%s\nParticipantes marcados: %d\nRecompensa: %d moedas" % ["Você foi o último participante!" if won else "Sua rodada terminou.",tagged_count,reward])
	_add_button(panel,"VOLTAR AO LOBBY",func(): _return_to_lobby())

func _return_to_lobby() -> void:
	match_running = false
	if is_instance_valid(safe_ring): safe_ring.visible = false
	_clear_match_nodes()
	_show_lobby()

func _clear_match_nodes() -> void:
	if is_instance_valid(player):
		player.queue_free()
	player = null
	for bot in bots:
		if is_instance_valid(bot):
			bot.queue_free()
	bots.clear()
	for pickup in pickups:
		if is_instance_valid(pickup):
			pickup.queue_free()
	pickups.clear()
	if is_instance_valid(inventory):
		inventory.queue_free()
	inventory = null
	if is_instance_valid(hud):
		hud.queue_free()
	hud = null
	if is_instance_valid(plane):
		plane.queue_free()
	plane = null

func _update_region_label() -> void:
	if not is_instance_valid(player):
		return
	var nearest := "CAMPO ABERTO"
	var best := 999999.0
	for region in REGIONS:
		var d: float = Vector2(player.global_position.x,player.global_position.z).distance_to(region.pos)
		if d < best and d < 55.0:
			best = d
			nearest = str(region.name)
	current_region = nearest
