extends Area3D

const VISUAL_FACTORY = preload("res://scripts/visual_factory.gd")

@export var item_name := "Suprimento"
var collected := false
var animation_clock := 0.0
var visual_root: Node3D

func _ready() -> void:
	collision_layer=0
	collision_mask=1
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius=1.25
	collision.shape=shape
	add_child(collision)
	visual_root = VISUAL_FACTORY.create_pickup(item_name)
	add_child(visual_root)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	animation_clock += delta
	if is_instance_valid(visual_root):
		visual_root.rotation.y += delta*0.9
		visual_root.position.y = sin(animation_clock*2.2)*0.10

func _on_body_entered(body: Node3D) -> void:
	if collected or body.name!="Player":
		return
	var inventory = get_tree().current_scene.get_node_or_null("Inventory")
	if inventory and inventory.add_item(item_name):
		collected=true
		queue_free()
