extends Area3D

@export var item_name := "Suprimento"
var collected := false

func _ready() -> void:
	collision_layer=0
	collision_mask=1
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius=1.25
	collision.shape=shape
	add_child(collision)
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size=Vector3(0.65,0.65,0.65)
	visual.mesh=mesh
	var material := StandardMaterial3D.new()
	material.albedo_color=Color("#e3b84b")
	visual.material_override=material
	add_child(visual)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if collected or body.name!="Player":
		return
	var inventory = get_tree().current_scene.get_node_or_null("Inventory")
	if inventory and inventory.add_item(item_name):
		collected=true
		queue_free()
