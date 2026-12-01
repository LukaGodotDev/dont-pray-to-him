extends Node
var log_lines := []
func _ready() -> void:
	Engine.time_scale = 6.0
	get_tree().change_scene_to_file.call_deferred("res://Scenes/menu/main_menu.tscn")
	await get_tree().create_timer(1.0).timeout
	print("1 menu: ", get_tree().current_scene.name)
	get_tree().change_scene_to_file("res://Scenes/bunker/bunker_room.tscn")
	await get_tree().create_timer(1.0).timeout
	var room: BunkerRoom = get_tree().current_scene
	print("2 bunker: dia ", DayManager.current_day, " comboios ", DayManager.convoys)
	var plan := {1: ["m1_hale_outpost", Vector2i(0,0)], 2: ["m4_wren_tower", Vector2i(4,7)], 3: ["m5_varen_bunker", Vector2i(1,2)]}
	for day in [1, 2, 3]:
		room.bulletin_ui.close()
		await get_tree().process_frame
		var q: DialogueData = load("res://Resources/Dialogues/Datas/Main/%s.tres" % plan[day][0])
		var side: DialogueData = DayManager.get_today_dialogues().filter(func(d): return not d.is_filho and not d.is_main_quest)[0]
		print("   dia ", day, ": ", DayManager.send_convoy(side, side.correct_coordinate), " (secundária) | ", DayManager.send_convoy(q, plan[day][1]), " (main) | moral ", DayManager.moral, " comboios ", DayManager.convoys)
		room.go_to_sleep()
		var t := 0.0
		while room.day_clock.sleeping and t < 40.0:
			await get_tree().create_timer(0.5).timeout
			t += 0.5 * Engine.time_scale
		print("   dormiu -> dia ", DayManager.current_day, " rodando=", DayManager.is_game_running)
	await get_tree().create_timer(1.0).timeout
	var end: EndGameUI = room.get_node("EndGameLayer/EndGame")
	print("3 final visivel=", end.visible, " | ", end.end_text.text.replace("\n", " / "))
	get_tree().quit()
