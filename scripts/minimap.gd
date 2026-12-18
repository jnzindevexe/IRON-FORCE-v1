extends Control

var player_node: Node3D
var bot_nodes: Array = []
var map_radius := 60.0

func _ready() -> void:
	custom_minimum_size = Vector2(142, 142)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var radius := min(size.x, size.y) * 0.47
	draw_circle(center, radius, Color(0.035, 0.08, 0.08, 0.82))
	draw_arc(center, radius, 0, TAU, 64, Color(0.75, 0.82, 0.72, 0.9), 2.0)
	if is_instance_valid(player_node):
		var p: Vector3 = player_node.global_position
		var point := center + Vector2(p.x, p.z) / map_radius * radius
		draw_circle(point, 4.5, Color(0.25, 0.85, 1.0))
	for bot in bot_nodes:
		if is_instance_valid(bot):
			var b: Vector3 = bot.global_position
			var point := center + Vector2(b.x, b.z) / map_radius * radius
			if point.distance_to(center) < radius:
				draw_circle(point, 2.2, Color(1.0, 0.72, 0.25))
