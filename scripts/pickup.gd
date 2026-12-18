extends Area3D

@export var item_name := "Suprimento"
var collected := false

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.15
	collision.shape = shape
	add_child(collision)
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.65, 0.65, 0.65)
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.85, 0.68, 0.18)
	visual.material_override = material
	add_child(visual)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if collected or not body.name == "Player":
		return
	var inventory = get_tree().current_scene.get_node_or_null("Inventory")
	if inventory and inventory.add_item(item_name):
		collected = true
		queue_free()
