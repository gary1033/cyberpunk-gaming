extends SceneTree
## Real decoder/player checks; no user saves or preferences are written.
var failed := false

func _initialize() -> void:
	call_deferred("_run")

func check(valid: bool, message: String) -> void:
	if not valid:
		failed = true
		push_error(message)

func _run() -> void:
	var audio = root.get_node("AudioManager")
	var gm = root.get_node("GameManager")
	gm.new_game()
	for name in ["rain_street", "rain_window", "equipment_room", "erosion_stable", "erosion_gap", "erosion_distance", "erosion_critical", "erosion_echo"]:
		var stream = load(audio.ATMOSPHERE_DIR + name + ".wav")
		check(stream is AudioStreamWAV and stream.get_length() > 0.01, "Decode " + name)
	audio.play_location_bgm("detective_office")
	await create_timer(1.1).timeout
	check(audio._ambience_player.playing, "Office ambience plays")
	check(audio._ambience_player.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "Ambience loops")
	check(audio._ambience_player.stream.loop_end > 0, "Loop includes decoded samples")
	audio._ambience_player.seek(audio._ambience_player.stream.get_length() - 0.1)
	await create_timer(0.35).timeout
	check(audio._ambience_player.playing and audio._ambience_player.get_playback_position() < 1.0, "Decoded ambience wraps at loop boundary")
	var player = audio._ambience_player
	audio.play_location_bgm("mei_ling_apartment")
	check(audio._ambience_player == player, "Shared ambience does not restart")
	audio.play_location_bgm("secret_lab")
	audio.play_location_bgm("rooftop")
	await create_timer(1.1).timeout
	check(audio._current_ambience.ends_with("rain_street.wav") and audio._ambience_player.playing and not audio._ambience_tail.playing, "Rapid travel leaves only newest ambience")
	gm.set_state(gm.GameState.DIALOGUE)
	check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambience")) == -4, "Dialogue ducks ambience")
	gm.set_state(gm.GameState.PAUSED)
	check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambience")) == -4, "Reading preserves dialogue mix")
	gm.set_state(gm.GameState.PLAYING)
	check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambience")) == 0, "Exploration restores ambience")
	audio.play_sfx("res://assets/audio/sfx/family_memory_fragment.ogg")
	audio.set_sfx_volume(0)
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Effects")), "Mute affects active audio immediately")
	check(audio._sfx_players[0].bus == "Effects" and AudioServer.get_bus_send(AudioServer.get_bus_index("Ambience")) == "Effects", "All effect layers obey same slider")
	audio.set_sfx_volume(0.25)
	check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Effects")) and is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Effects")), linear_to_db(0.25)), "Restore volume changes bus gain")
	for example in [[0, "stable"], [29, "stable"], [30, "gap"], [59, "gap"], [60, "distance"], [84, "distance"], [85, "critical"], [100, "critical"]]:
		check(audio.get_erosion_cue(example[0], false).ends_with("erosion_" + example[1] + ".wav"), "Threshold " + str(example[0]))
	check(audio.get_erosion_cue(85, true).ends_with("erosion_echo.wav") and audio.get_erosion_cue(84, true).ends_with("erosion_distance.wav"), "Echo needs critical erosion and explicit consent")
	gm.decisions.eye_erosion = 27
	check(gm.perform_eagle_eye_scan(20), "Real scan succeeds")
	check(audio._erosion_player.playing and audio._erosion_player.stream.resource_path.ends_with("erosion_gap.wav"), "Real scan emits post-cost cue")
	audio._erosion_player.stop()
	gm.eagle_eye_energy = 0
	check(not gm.perform_eagle_eye_scan(20) and not audio._erosion_player.playing, "Failed scan stays silent")
	gm.add_eye_erosion(0)
	check(not audio._erosion_player.playing, "Zero cost stays silent")
	gm.decisions.eye_erosion = 84
	gm.decisions.echo_intrusion = "allowed"
	gm.add_eye_erosion(18)
	check(audio._erosion_player.stream.resource_path.ends_with("erosion_echo.wav"), "Allowed deep read plays echo tail")
	audio._erosion_player.stop()
	gm.add_eye_erosion(18)
	check(not audio._erosion_player.playing, "Capped erosion does not replay cue")
	gm.load_save_data(gm.get_save_data())
	check(not audio._erosion_player.playing, "Load is not a new erosion event")
	gm.set_dialogue_flag("final_choice_resolved")
	gm.add_eye_erosion(18)
	check(not audio._erosion_player.playing, "Frozen ending stays silent")
	for ending in ["ending_a_justice", "ending_b_grey_deal", "ending_c_memory_rebirth"]:
		audio.play_ending_music(ending)
		await create_timer(1.1).timeout
		var expected: String = {"ending_a_justice": audio.THEME_BGM, "ending_b_grey_deal": audio.INVESTIGATION_BGM, "ending_c_memory_rebirth": ""}[ending]
		check(audio._current_bgm == expected, "Ending music " + ending)
		if ending == "ending_c_memory_rebirth":
			check(not audio._bgm_player.playing and not audio._ambience_player.playing, "Memory ending leaves silence")
		gm.decisions.resolved_ending = ending
		gm.set_dialogue_flag("case_resolved")
		audio.play_location_bgm("office_epilogue")
		check(audio._current_bgm == expected, "Epilogue preserves chosen ending")
	audio.play_location_bgm("main_menu")
	await create_timer(1.1).timeout
	check(audio._current_bgm == audio.THEME_BGM and audio._bgm_player.playing and not audio._ambience_player.playing, "Menu restores theme with no stale environment")
	audio.release_playback()
	audio.play_ambience(audio.ATMOSPHERE_DIR + "rain_street.wav")
	audio._on_erosion_increased(90)
	check(not audio._erosion_player.playing and not audio._ambience_player.playing and audio._ambience_player.stream == null, "Shutdown prevents late playback")
	await create_timer(0.25).timeout
	print("AUDIO_ATMOSPHERE_" + ("FAIL" if failed else "PASS"))
	quit(1 if failed else 0)
