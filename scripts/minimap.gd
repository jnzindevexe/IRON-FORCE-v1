extends Control

var player_node: Node3D
var bot_nodes: Array = []
var map_radius := 270.0
var safe_radius := 230.0
var expanded := false

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	custom_minimum_size=Vector2(150,150)

func _process(_delta: float) -> void:
	if is_instance_valid(get_parent()) and get_parent().get_parent().has_method("get"):
		var controller: Node = get_parent().get_parent()
		if controller.get("zone_radius")!=null:
			safe_radius=float(controller.get("zone_radius"))
	queue_redraw()

func _draw() -> void:
	var center:=size*0.5
	var radius:=minf(size.x,size.y)*0.46
	draw_circle(center,radius,Color(0.035,0.075,0.09,0.92))
	draw_arc(center,radius,0,TAU,96,Color("#d8dfd0"),2.0)
	draw_circle(center,radius*safe_radius/map_radius,Color(0.95,0.7,0.22,0.12),false,2.0)
	for point in [Vector2(-35,-25),Vector2(145,65),Vector2(-145,85),Vector2(-105,-125),Vector2(55,-145),Vector2(125,-35)]:
		var p:=center+point/map_radius*radius
		draw_circle(p,4.0,Color("#9aa7a1"))
	if is_instance_valid(player_node):
		var p3:Vector3=player_node.global_position
		var p:=center+Vector2(p3.x,p3.z)/map_radius*radius
		draw_circle(p,5.0,Color("#37d8ff"))
	for bot in bot_nodes:
		if is_instance_valid(bot):
			var b:Vector3=bot.global_position
			var p:=center+Vector2(b.x,b.z)/map_radius*radius
			if p.distance_to(center)<radius:
				draw_circle(p,2.4,Color("#ffb74d"))
