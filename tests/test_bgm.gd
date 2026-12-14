extends SceneTree
## Godot --headless --path . --script res://tests/test_bgm.gd

var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures.append(message)
		push_error(message)

# The first frame can include project loading time. Measure audio movement
# directly instead of sampling once after a simulation-time delay.
func _wraps_at_end(player: AudioStreamPlayer, length: float) -> bool:
	player.seek(length - 0.35)
	var deadline := Time.get_ticks_msec() + 2000
	var reached_tail := false
	while player.playing and Time.get_ticks_msec() < deadline:
		var position := player.get_playback_position()
		if position >= length - 0.5:
			reached_tail = true
		elif reached_tail and position > 0.0 and position < 2.0:
			return true
		await process_frame
	return false


func _run() -> void:
	var manager = root.get_node("AudioManager")
	_check(manager.is_runtime_audio_ready("res://assets/audio/sfx/family_memory_fragment.ogg"), "Licensed memory SFX passes the header guard")
	_check(manager.is_runtime_audio_ready(manager.THEME_BGM), "Real OGG passes the header guard")
	var full_tracks := [manager.THEME_BGM, manager.CLUB_BGM, manager.INVESTIGATION_BGM,
		manager.STREET_BGM, manager.MEMORY_BGM, manager.RECORDS_BGM, manager.ECHO_HQ_BGM]
	for path in full_tracks:
		var stream := load(path) as AudioStreamOggVorbis
		var minimum_length := 47.9 if path == manager.RECORDS_BGM else 60.0
		_check(stream != null and stream.get_length() > minimum_length, "Full OGG must decode: " + path)
		if stream == null:
			continue
		manager.play_bgm(path, false)
		_check(manager._bgm_player.playing and manager._bgm_player.stream.loop, "BGM starts and loops")
		_check(await _wraps_at_end(manager._bgm_player, stream.get_length()), "Playback wraps at track end: " + path)

	for path in [manager.OFFICE_BGM, manager.BIRTHDAY_BGM, manager.BACKROOM_BGM]:
		var stream := load(path) as AudioStreamOggVorbis
		_check(stream != null and stream.get_length() > 19.0 and stream.get_length() < 27.0, "First arrangement decodes: " + path)
		manager.play_bgm(path, false)
		_check(await _wraps_at_end(manager._bgm_player, stream.get_length()), "First arrangement loops: " + path)

	var score: Array = manager.CHAPTER_TWO_ROOMS.values()
	for key in manager.DIALOGUE_THEMES:
		if key != "birthday":
			score.append(manager.DIALOGUE_THEMES[key])
	score.append(manager.AUCTION_LAYER)
	var heard := {}
	for path in score:
		var stream := load(path) as AudioStreamOggVorbis
		_check(stream != null and stream.get_length() > 28.0, "Chapter two OGG decodes: " + path)
		if stream == null:
			continue
		heard[path] = true
		manager.play_bgm(path, false)
		_check(await _wraps_at_end(manager._bgm_player, stream.get_length()), "Chapter two loop: " + path)
	_check(heard.size() == 13, "Six locations, six dramatic cues and a door layer")

	# A track that reaches its end and stops must not satisfy the loop check.
	var control := AudioStreamPlayer.new()
	root.add_child(control)
	control.stream = load(manager.OFFICE_BGM).duplicate()
	control.stream.loop = false
	control.play()
	var wrapped := await _wraps_at_end(control, control.stream.get_length())
	var stopped := not wrapped and not control.playing
	_check(stopped, "A non-looping stream must reach its end and stop")
	if stopped:
		print("BGM_NO_LOOP_CONTROL_PASS")
	control.queue_free()

	# Real scene entry must select its music, including a directly launched location.
	for entry in [
		["main_menu", manager.THEME_BGM], ["detective_office", manager.OFFICE_BGM],
		["abyss_bar_backroom", manager.BACKROOM_BGM], ["abyss_bar", manager.CLUB_BGM],
		["secret_lab", manager.INVESTIGATION_BGM], ["civic_archive", manager.CHAPTER_TWO_ROOMS.civic_archive],
		["bitstorm_cafe", manager.CHAPTER_TWO_ROOMS.bitstorm_cafe], ["sewer_passage", manager.CHAPTER_TWO_ROOMS.sewer_passage],
		["abandoned_warehouse", manager.CHAPTER_TWO_ROOMS.abandoned_warehouse], ["zhengtek_exterior", manager.CHAPTER_TWO_ROOMS.zhengtek_exterior],
		["recovery_annex", manager.THEME_BGM], ["east_district_street", manager.STREET_BGM],
		["old_city_police_outpost", manager.RECORDS_BGM], ["referral_waiting_station", manager.CHAPTER_TWO_ROOMS.referral_waiting_station],
		["echo_network_hq", manager.ECHO_HQ_BGM], ["memory_space", manager.MEMORY_BGM],
		["memory_black_market", manager.CLUB_BGM],
	]:
		await root.get_node("SceneManager").change_scene(entry[0])
		_check(manager._current_bgm == entry[1], "Scene BGM: " + entry[0])
	var club_player = manager._bgm_player
	club_player.seek(20.0)
	await root.get_node("SceneManager").change_scene("auction_handover_room")
	var door_bus := AudioServer.get_bus_index(manager.CLUB_BEHIND_DOOR_BUS)
	_check(manager._bgm_player == club_player and club_player.get_playback_position() >= 20.0, "Club beat continues through door")
	_check(club_player.bus == manager.CLUB_BEHIND_DOOR_BUS and AudioServer.get_bus_send(door_bus) == &"Music", "Door mix follows music slider")
	_check(AudioServer.get_bus_effect(door_bus, 0) is AudioEffectLowPassFilter and AudioServer.get_bus_volume_db(door_bus) < 0.0, "Closed door filters and attenuates club track")
	var latch = manager._auction_player
	_check(latch.playing and latch.stream.loop and latch.stream.resource_path == manager.AUCTION_LAYER and latch.bus == &"Music", "Auction latch joins filtered beat")
	await root.get_node("SceneManager").change_scene("memory_black_market")
	_check(not latch.playing and latch.stream == null, "Door layer stays behind")
	_check(manager._bgm_player == club_player and club_player.bus == &"Music", "Returning to market restores full mix")
	manager.play_location_bgm("auction_handover_room")
	manager.set_dialogue_bgm(manager.DIALOGUE_THEMES.ghost_line)
	_check(not latch.playing, "Private channel has no auction layer")
	manager.set_dialogue_bgm("")
	_check(latch.playing and manager._current_bgm == manager.CLUB_BGM, "Door layer restored after call")
	manager.stop_bgm(false)
	_check(not latch.playing, "Stop includes auction percussion")
	await root.get_node("SceneManager").change_scene("mei_ling_apartment")
	var dialogue = get_first_node_in_group("dialogue_system")
	var family = preload("res://scripts/data/dialogue_data.gd").get_dialogue("ch1_family_memory_clip")
	dialogue.start_dialogue(family)
	_check(manager._current_bgm == manager.BIRTHDAY_BGM, "Birthday cue starts with playback")
	var player = manager._bgm_player
	dialogue._advance(true)
	_check(player == manager._bgm_player, "Birthday cue continues across lines")
	var snap: Dictionary = dialogue.get_snapshot()
	snap.entries[0].erase("dialogue_bgm")
	dialogue.end_dialogue()
	_check(manager._current_bgm == manager.INVESTIGATION_BGM, "Return to apartment music")
	dialogue.restore_snapshot(snap)
	_check(manager._current_bgm == manager.BIRTHDAY_BGM, "Old mid-memory save restores cue")
	await root.get_node("SceneManager").change_scene("abyss_bar")
	dialogue = get_first_node_in_group("dialogue_system")
	var gm = root.get_node("GameManager")
	gm.set_dialogue_flag("ajie_terminal_verified")
	dialogue.start_dialogue(preload("res://scripts/data/dialogue_data.gd").get_dialogue("ch1_ajie_statement_check"))
	_check(manager._current_bgm == manager.CLUB_BGM, "Normal questioning keeps bar music")
	dialogue._jump_to_label("statement_coerced")
	_check(manager._current_bgm == manager.BACKROOM_BGM, "Pressure changes score")
	dialogue.end_dialogue()
	_check(manager._current_bgm == manager.CLUB_BGM, "End of pressure restores bar music")
	manager.play_bgm(manager.THEME_BGM, false)
	await create_timer(0.2).timeout
	var before: float = manager._bgm_player.get_playback_position()
	manager.play_bgm(manager.THEME_BGM)
	_check(manager._bgm_player.get_playback_position() >= before, "Same track does not restart")
	manager.play_bgm(manager.CLUB_BGM)
	manager.play_bgm(manager.INVESTIGATION_BGM)
	manager.set_bgm_volume(0.0)
	_check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "Mute during crossfade")
	manager.set_bgm_volume(0.25)
	await create_timer(1.2).timeout
	_check(manager._bgm_player.playing and not manager._bgm_player_2.playing and manager._current_bgm == manager.INVESTIGATION_BGM, "Newest rapid request survives old fade")
	_check(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")), linear_to_db(0.25)), "Fade preserves slider volume")
	manager.stop_bgm()
	manager.play_bgm(manager.CLUB_BGM)
	await create_timer(1.2).timeout
	_check(manager._bgm_player.playing and manager._current_bgm == manager.CLUB_BGM, "Old stop cannot stop new music")
	manager.play_bgm(manager.THEME_BGM)
	manager.stop_bgm(false)
	await create_timer(1.2).timeout
	_check(not manager._bgm_player.playing and not manager._bgm_player_2.playing, "Stop cancels both crossfade players")
	if current_scene:
		current_scene.queue_free()
	await process_frame
	print("BGM_%s: checks=%d failures=%s" % ["PASS" if failures.is_empty() else "FAIL", checks, JSON.stringify(failures)])
	quit(0 if failures.is_empty() else 1)
