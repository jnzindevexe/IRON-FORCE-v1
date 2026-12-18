extends SceneTree

func _initialize() -> void:
	call_deferred("_run_match_smoke_test")

func _run_match_smoke_test() -> void:
	var packed_scene: PackedScene = load("res://scenes/main.tscn")
	var game: Node = packed_scene.instantiate()
	root.add_child(game)
	await process_frame
	game.call("_start_match")
	await process_frame
	var participants: Array = game.get("bots")
	if participants.size() != 49:
		push_error("Expected 49 AI participants, got %d" % participants.size())
		quit(1)
		return
	if not bool(game.get("match_running")):
		push_error("Match did not enter the running state.")
		quit(1)
		return
	if not is_instance_valid(game.get("player")):
		push_error("Player was not created.")
		quit(1)
		return
	game.call("_return_to_lobby")
	await process_frame
	quit(0)
