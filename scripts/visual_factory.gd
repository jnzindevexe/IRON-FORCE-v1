extends RefCounted
class_name IronForceVisualFactory

static func material(color: Color, metallic := 0.0, roughness := 0.82, glow := false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic
	mat.roughness = roughness
	if glow:
		mat.emission_enabled = true
		mat.emission = color
	return mat

static func part(parent: Node3D, mesh: Mesh, at: Vector3, mat: Material, rot := Vector3.ZERO, label := "Part") -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = at
	node.rotation = rot
	node.material_override = mat
	parent.add_child(node)
	return node

static func box(parent: Node3D, at: Vector3, dimensions: Vector3, color: Color, label := "Panel") -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	return part(parent, mesh, at, material(color), Vector3.ZERO, label)

static func sphere(parent: Node3D, at: Vector3, radius: float, color: Color, label := "Detail") -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 8
	return part(parent, mesh, at, material(color), Vector3.ZERO, label)

static func cylinder(parent: Node3D, at: Vector3, top: float, bottom: float, height: float, color: Color, label := "Cylinder") -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 10
	return part(parent, mesh, at, material(color), Vector3.ZERO, label)

static func create_character(primary: Color, secondary: Color, skin: Color, is_bot := false) -> Node3D:
	var root := Node3D.new()
	root.name = "StylizedCharacter"
	var dark := primary.darkened(0.42)
	var bright := primary.lightened(0.32)
	var torso := CapsuleMesh.new()
	torso.radius = 0.34
	torso.height = 0.92
	part(root, torso, Vector3(0,0.12,0), material(primary), Vector3.ZERO, "Torso")
	box(root, Vector3(0,0.20,0.285), Vector3(0.38,0.40,0.055), secondary, "ChestPanel")
	box(root, Vector3(0,0.43,0.02), Vector3(0.46,0.10,0.42), dark, "ShoulderCollar")
	box(root, Vector3(0,-0.36,0), Vector3(0.48,0.20,0.36), dark, "UtilityBelt")
	box(root, Vector3(0,-0.37,0.205), Vector3(0.16,0.10,0.035), bright, "BeltEmblem")
	cylinder(root, Vector3(0,0.66,0), 0.105, 0.12, 0.18, skin, "Neck")
	sphere(root, Vector3(0,0.91,0), 0.235, skin, "Head")
	sphere(root, Vector3(0,1.045,-0.015), 0.205, dark, "HairCap")
	box(root, Vector3(0,0.91,0.208), Vector3(0.25,0.075,0.035), Color("#dce9ed"), "SportVisor")
	box(root, Vector3(0,0.91,0.232), Vector3(0.11,0.025,0.018), Color("#46d7ed"), "VisorHighlight")
	for side in [-1.0,1.0]:
		var arm := Node3D.new()
		arm.name = "Arm_L" if side < 0 else "Arm_R"
		arm.position = Vector3(side*0.43,0.38,0)
		root.add_child(arm)
		cylinder(arm, Vector3(0,-0.20,0), 0.105,0.12,0.42,primary,"UpperArm")
		sphere(arm, Vector3(0,-0.03,0),0.13,secondary,"ShoulderPad")
		cylinder(arm, Vector3(0,-0.49,0.015),0.085,0.10,0.28,bright,"ForearmGuard")
		sphere(arm, Vector3(0,-0.68,0.04),0.095,dark,"Glove")
	for side in [-1.0,1.0]:
		var leg := Node3D.new()
		leg.name = "Leg_L" if side < 0 else "Leg_R"
		leg.position = Vector3(side*0.19,-0.43,0)
		root.add_child(leg)
		cylinder(leg,Vector3(0,-0.18,0),0.13,0.15,0.38,dark,"Thigh")
		box(leg,Vector3(0,-0.38,0.13),Vector3(0.19,0.13,0.08),secondary,"KneePad")
		cylinder(leg,Vector3(0,-0.59,0),0.105,0.12,0.30,primary,"Shin")
		box(leg,Vector3(0,-0.78,0.075),Vector3(0.25,0.14,0.38),dark,"Boot")
	box(root,Vector3(0,0.02,-0.29),Vector3(0.48,0.54,0.22),dark,"Backpack")
	box(root,Vector3(0,0.10,-0.415),Vector3(0.28,0.24,0.025),secondary,"PackBadge")
	box(root,Vector3(-0.18,0.16,0.31),Vector3(0.055,0.22,0.025),bright,"ShoulderStripe")
	if is_bot:
		sphere(root,Vector3(0,1.20,0),0.045,bright,"BotMarker")
	return root

static func create_tree(scale_value := 1.0, variant := 0) -> Node3D:
	var root := Node3D.new()
	root.name = "CanopyTree"
	var bark_colors := [Color("#60452f"),Color("#705039"),Color("#514b39")]
	var leaf_colors := [Color("#2d6745"),Color("#39734a"),Color("#547b45"),Color("#286052")]
	var trunk_height := randf_range(2.5,3.6) * scale_value
	cylinder(root,Vector3(0,trunk_height*0.5,0),0.18*scale_value,0.30*scale_value,trunk_height,bark_colors[variant%3],"Bark")
	for branch in range(3):
		var side := -1.0 if branch%2==0 else 1.0
		cylinder(root,Vector3(side*0.38*scale_value,trunk_height*0.70,0),0.07*scale_value,0.11*scale_value,0.95*scale_value,bark_colors[variant%3],"Branch")
	for layer in range(3):
		var crown := SphereMesh.new()
		var radius := (1.15 + float(2-layer)*0.16) * scale_value
		crown.radius = radius
		crown.height = radius*1.65
		crown.radial_segments = 10
		crown.rings = 7
		var offset := Vector3(0,trunk_height+float(layer)*0.62*scale_value,0)
		part(root,crown,offset,material(leaf_colors[(variant+layer)%leaf_colors.size()]),Vector3.ZERO,"LeafCanopy")
	return root

static func create_building(dimensions: Vector3, wall_color: Color, variant := 0) -> StaticBody3D:
	var root := StaticBody3D.new()
	root.name = "DetailedBuilding"
	var wall := BoxMesh.new()
	wall.size = dimensions
	part(root,wall,Vector3.ZERO,material(wall_color,0.0,0.92),Vector3.ZERO,"StuccoWalls")
	var roof_colors := [Color("#69463d"),Color("#4b5960"),Color("#806347")]
	var roof := BoxMesh.new()
	roof.size = Vector3(dimensions.x+0.8,0.42,dimensions.z+0.8)
	part(root,roof,Vector3(0,dimensions.y*0.5+0.18,0),material(roof_colors[variant%3],0.0,0.9),Vector3.ZERO,"Roof")
	var front := dimensions.z*0.5+0.035
	box(root,Vector3(0,-dimensions.y*0.5+0.95,front),Vector3(1.05,1.9,0.09),Color("#3e342e"),"FrontDoor")
	box(root,Vector3(0,-dimensions.y*0.5+1.02,front+0.06),Vector3(0.82,1.68,0.045),Color("#86664b"),"DoorInset")
	for side in [-1.0,1.0]:
		box(root,Vector3(side*dimensions.x*0.29,0.18,front),Vector3(0.92,0.78,0.08),Color("#d5e7e4"),"WindowGlass")
		box(root,Vector3(side*dimensions.x*0.29,0.18,front+0.055),Vector3(0.08,0.88,0.05),Color("#4b5a5b"),"WindowFrame")
		box(root,Vector3(side*dimensions.x*0.29,0.18,front+0.06),Vector3(1.0,0.07,0.05),Color("#4b5a5b"),"WindowFrame")
	box(root,Vector3(0,-dimensions.y*0.5+0.18,front+0.08),Vector3(dimensions.x*0.72,0.12,0.16),Color("#d4c29b"),"FrontStep")
	box(root,Vector3(0,dimensions.y*0.5+0.44,0),Vector3(0.16,0.30,0.16),Color("#8c8271"),"Chimney")
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	root.add_child(collision)
	return root

static func create_lamppost(height := 5.0) -> Node3D:
	var root := Node3D.new()
	cylinder(root,Vector3(0,height*0.5,0),0.09,0.13,height,Color("#3d4b50"),"Pole")
	box(root,Vector3(0,height,0),Vector3(0.8,0.16,0.8),Color("#46585b"),"LampHousing")
	sphere(root,Vector3(0,height-0.16,0),0.24,Color("#f8d98b"),"LampGlow")
	return root

static func create_pickup(item_name: String) -> Node3D:
	var root := Node3D.new()
	root.name = "Pickup_" + item_name.replace(" ","")
	var colors := {
		"Kit médico": Color("#d94e55"),
		"Colete": Color("#e1a83f"),
		"Mochila": Color("#4e9a85"),
		"Bebida energética": Color("#4aa6db"),
		"Suprimento": Color("#c9a56c")
	}
	var accent: Color = colors.get(item_name,Color("#c9a56c"))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.46
	ring.outer_radius = 0.52
	ring.rings = 8
	ring.ring_segments = 16
	part(root,ring,Vector3(0,0.12,0),material(accent,true,0.45,true),Vector3.ZERO,"GlowRing")
	match item_name:
		"Kit médico":
			box(root,Vector3(0,0.72,0),Vector3(0.72,0.62,0.48),Color("#f1eee4"),"MedicalCase")
			box(root,Vector3(0,0.72,0.255),Vector3(0.16,0.48,0.035),accent,"MedicalCross")
			box(root,Vector3(0,0.72,0.255),Vector3(0.46,0.16,0.035),accent,"MedicalCross")
		"Colete":
			box(root,Vector3(0,0.72,0),Vector3(0.68,0.72,0.30),accent,"VestBody")
			box(root,Vector3(0,0.72,0.18),Vector3(0.18,0.52,0.04),Color("#f0d28a"),"VestStripe")
		"Mochila":
			box(root,Vector3(0,0.72,0),Vector3(0.62,0.72,0.38),accent,"PackBody")
			box(root,Vector3(0,0.70,0.22),Vector3(0.38,0.28,0.06),Color("#d8e1cf"),"PackPocket")
		"Bebida energética":
			cylinder(root,Vector3(0,0.72,0),0.20,0.20,0.72,accent,"EnergyCan")
			cylinder(root,Vector3(0,1.10,0),0.20,0.20,0.06,Color("#d8e1e3"),"CanTop")
			box(root,Vector3(0,0.72,0.205),Vector3(0.18,0.22,0.025),Color("#f4f0d9"),"CanLabel")
		_:
			box(root,Vector3(0,0.72,0),Vector3(0.68,0.68,0.68),accent,"SupplyCrate")
			box(root,Vector3(0,0.72,0.355),Vector3(0.72,0.12,0.045),Color("#e8d6a5"),"CrateBand")
	return root

static func create_parachute(color: Color) -> Node3D:
	var root := Node3D.new()
	root.name = "ParachuteRig"
	var canopy := SphereMesh.new()
	canopy.radius = 1.55
	canopy.height = 0.95
	canopy.radial_segments = 16
	canopy.rings = 8
	var dome := part(root,canopy,Vector3(0,2.8,0),material(color,0.0,0.72),Vector3.ZERO,"Canopy")
	dome.scale = Vector3(1.0,0.48,1.0)
	for x_side in [-1.0,1.0]:
		for z_side in [-1.0,1.0]:
			var start := Vector3(x_side*1.05,2.45,z_side*0.72)
			var finish := Vector3(0.0,0.78,0.0)
			var direction := finish-start
			var cable := CylinderMesh.new()
			cable.top_radius = 0.012
			cable.bottom_radius = 0.012
			cable.height = direction.length()
			var line := part(root,cable,(start+finish)*0.5,material(Color("#e5e6dc")),Vector3.ZERO,"SuspensionLine")
			line.quaternion = Quaternion(Vector3.UP,direction.normalized())
	return root

static func create_rock(scale_value := 1.0) -> Node3D:
	var root := Node3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 1.5
	mesh.radial_segments = 7
	mesh.rings = 4
	var rock := part(root,mesh,Vector3(0,0.42*scale_value,0),material(Color("#72766d"),0.0,1.0),Vector3.ZERO,"Rock")
	rock.scale = Vector3(1.2,0.8,0.9)*scale_value
	return root
