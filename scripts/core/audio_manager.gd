extends Node
## AudioManager - Handles BGM and SFX playback with crossfade support.

var _bgm_player: AudioStreamPlayer
var _bgm_player_2: AudioStreamPlayer  # For crossfade
var _sfx_players: Array[AudioStreamPlayer] = []
const MAX_SFX_PLAYERS := 8
const SAMPLE_PREVIEW := "res://assets/audio/sfx/market_sample_preview.ogg"
const BGM_DIR := "res://assets/audio/bgm/"
const THEME_BGM := BGM_DIR + "welcome_mix_110bpm.ogg"
const CLUB_BGM := BGM_DIR + "night_club_chill_100bpm.ogg"
const INVESTIGATION_BGM := BGM_DIR + "strange_experiments_80bpm.ogg"
const OFFICE_BGM := BGM_DIR + "office_inquiry.ogg"
const BIRTHDAY_BGM := BGM_DIR + "birthday_memory.ogg"
const BACKROOM_BGM := BGM_DIR + "backroom_pressure.ogg"
const STREET_BGM := BGM_DIR + "empty_city.ogg"
const MEMORY_BGM := BGM_DIR + "first_light_particles.ogg"
const RECORDS_BGM := BGM_DIR + "unsolved_investigation.ogg"
const ECHO_HQ_BGM := BGM_DIR + "pondering_the_cosmos.ogg"
const CHAPTER_TWO_ROOMS := {
	"bitstorm_cafe": BGM_DIR + "bitstorm_after_hours.ogg",
	"sewer_passage": BGM_DIR + "pipe_current.ogg",
	"abandoned_warehouse": BGM_DIR + "last_crate.ogg",
	"zhengtek_exterior": BGM_DIR + "rear_gate.ogg",
	"civic_archive": BGM_DIR + "carbon_room.ogg",
	"referral_waiting_station": BGM_DIR + "waiting_room.ogg",
}
const DIALOGUE_THEMES := {
	"birthday": BIRTHDAY_BGM,
	"diary": BGM_DIR + "desk_margin.ogg",
	"family_call": BGM_DIR + "line_open.ogg",
	"ghost_line": BGM_DIR + "private_channel.ogg",
	"signature": BGM_DIR + "under_seal.ogg",
	"sample_price": BGM_DIR + "asking_price.ogg",
	"down_ten": BGM_DIR + "down_ten.ogg",
}
const AUCTION_LAYER := BGM_DIR + "auction_lock.ogg"
var _auction_player: AudioStreamPlayer
var _auction_fade: Tween
const CLUB_BEHIND_DOOR_BUS := &"ClubBehindDoor"
var _club_behind_door := false
var _dialogue_return_bgm := ""
var _bgm_tween: Tween
var _shutting_down := false
var _volume_tweens: Dictionary = {}

var bgm_volume: float = 0.18
var sfx_volume: float = 1.0
var _current_bgm: String = ""
const ATMOSPHERE_DIR := "res://assets/audio/atmosphere/"
var _ambience_player: AudioStreamPlayer
var _ambience_tail: AudioStreamPlayer
var _ambience_tween: Tween
var _current_ambience := ""
var _erosion_player: AudioStreamPlayer

func _ready() -> void:
	# Keep the volume slider independent of the crossfade envelopes.
	if AudioServer.get_bus_index("Music") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "Music")
	if AudioServer.get_bus_index("MusicContext") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "MusicContext")
	AudioServer.move_bus(AudioServer.get_bus_index("MusicContext"), 1)
	AudioServer.set_bus_send(AudioServer.get_bus_index("Music"), "MusicContext")
	if AudioServer.get_bus_index(CLUB_BEHIND_DOOR_BUS) == -1:
		AudioServer.add_bus()
		var door_bus := AudioServer.bus_count - 1
		AudioServer.set_bus_name(door_bus, CLUB_BEHIND_DOOR_BUS)
		AudioServer.set_bus_send(door_bus, "Music")
		var low_pass := AudioEffectLowPassFilter.new()
		low_pass.cutoff_hz = 420.0
		AudioServer.add_bus_effect(door_bus, low_pass)
		AudioServer.set_bus_volume_db(door_bus, -8.0)
	GameManager.game_state_changed.connect(_on_game_state_changed)
	GameManager.erosion_increased.connect(_on_erosion_increased)
	GameManager.evidence_collected.connect(func(_evidence_id: String): play_optional_sfx("res://assets/audio/sfx/evidence_collect.ogg"))
	set_bgm_volume(bgm_volume)
	# BGM players
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "Music"
	add_child(_bgm_player)

	_bgm_player_2 = AudioStreamPlayer.new()
	_bgm_player_2.bus = "Music"
	add_child(_bgm_player_2)
	_auction_player = AudioStreamPlayer.new()
	_auction_player.bus = "Music"
	add_child(_auction_player)
	for bus_name in ["Effects", "Ambience"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
	AudioServer.set_bus_send(AudioServer.get_bus_index("Ambience"), "Effects")
	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.bus = "Ambience"
	add_child(_ambience_player)
	_ambience_tail = AudioStreamPlayer.new()
	_ambience_tail.bus = "Ambience"
	add_child(_ambience_tail)
	_erosion_player = AudioStreamPlayer.new()
	_erosion_player.bus = "Effects"
	_erosion_player.volume_db = -14.0
	add_child(_erosion_player)
	set_sfx_volume(sfx_volume)

	# SFX player pool
	for i in MAX_SFX_PLAYERS:
		var player := AudioStreamPlayer.new()
		player.bus = "Effects"
		add_child(player)
		_sfx_players.append(player)

func play_location_bgm(location: String, resumed_ending: String = "") -> void:
	_dialogue_return_bgm = ""
	_club_behind_door = location == "auction_handover_room"
	# Location changes also cancel lingering one-shots and ending silence.
	_erosion_player.stop()
	for player in _sfx_players:
		player.stop()
	if not resumed_ending.is_empty():
		play_ending_music(resumed_ending)
		return
	if location == "office_epilogue" and GameManager.get_dialogue_flag("case_resolved"):
		play_ending_music(str(GameManager.decisions.get("resolved_ending", "")))
		return
	play_ambience(get_location_ambience(location))
	if CHAPTER_TWO_ROOMS.has(location):
		play_bgm(CHAPTER_TWO_ROOMS[location])
		return
	match location:
		"main_menu", "rooftop", "office_epilogue", "recovery_annex":
			play_bgm(THEME_BGM)
		"detective_office":
			play_bgm(OFFICE_BGM)
		"abyss_bar_backroom":
			play_bgm(BACKROOM_BGM)
		"east_district_street":
			play_bgm(STREET_BGM)
		"memory_space":
			play_bgm(MEMORY_BGM)
		"old_city_police_outpost":
			play_bgm(RECORDS_BGM)
		"echo_network_hq":
			play_bgm(ECHO_HQ_BGM)
		"abyss_bar", "memory_black_market", "auction_handover_room":
			play_bgm(CLUB_BGM)
		_:
			play_bgm(INVESTIGATION_BGM)

# The filtered music continues through the door. The lock percussion is
# local to the auction room, so it must also leave on a dialogue cue or load.
func _mix_auction_layer(active: bool) -> void:
	if not active:
		if _auction_fade:
			_auction_fade.kill()
		_auction_player.stop()
		_auction_player.stream = null
		return
	if _auction_player.playing:
		return
	var stream := load(AUCTION_LAYER) as AudioStreamOggVorbis
	if not stream:
		return
	stream.loop = true
	_auction_player.stream = stream
	_auction_player.volume_db = -38.0
	_auction_player.play(fmod(_bgm_player.get_playback_position(), stream.get_length()))
	_auction_fade = create_tween()
	_auction_fade.tween_property(_auction_player, "volume_db", -3.5, 0.65)

func set_dialogue_bgm(path: String) -> void:
	if path.is_empty():
		if not _dialogue_return_bgm.is_empty():
			var previous := _dialogue_return_bgm
			_dialogue_return_bgm = ""
			play_bgm(previous)
	elif path != _current_bgm:
		if _dialogue_return_bgm.is_empty():
			_dialogue_return_bgm = _current_bgm
		play_bgm(path)

func get_location_ambience(location: String) -> String:
	match location:
		"east_district_street", "zhengtek_exterior", "rooftop", "sewer_passage":
			return ATMOSPHERE_DIR + "rain_street.wav"
		"detective_office", "mei_ling_apartment", "old_city_police_outpost", "office_epilogue":
			return ATMOSPHERE_DIR + "rain_window.wav"
		"hao_ran_workshop", "bitstorm_cafe", "echo_network_hq", "secret_lab":
			return ATMOSPHERE_DIR + "equipment_room.wav"
	return ""

func play_ambience(path: String) -> void:
	if _shutting_down or (path == _current_ambience and (path.is_empty() or _ambience_player.playing)):
		return
	var stream: AudioStream
	if not path.is_empty():
		stream = load(path) as AudioStream
		if stream == null:
			return
		stream = stream.duplicate()
		if stream is AudioStreamWAV:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_begin = 0
			stream.loop_end = int(round(stream.get_length() * stream.mix_rate))
	_current_ambience = path
	if _ambience_tween:
		_ambience_tween.kill()
	_ambience_tail.stop()
	var previous := _ambience_player
	_ambience_player = _ambience_tail
	_ambience_tail = previous
	_ambience_tween = create_tween().set_parallel(true)
	_ambience_tween.tween_property(_ambience_tail, "volume_db", -80.0, 1.0)
	if stream:
		_ambience_player.stream = stream
		_ambience_player.volume_db = -80.0
		_ambience_player.play()
		_ambience_tween.tween_property(_ambience_player, "volume_db", -20.0, 1.0)
	_ambience_tween.chain().tween_callback(_ambience_tail.stop)

func play_ending_music(ending: String) -> void:
	_dialogue_return_bgm = ""
	_club_behind_door = false
	# Reuse the score: public disclosure opens out, the deal stays uneasy,
	# memory rebirth leaves silence. No timer can restart music after a scene change.
	match ending:
		"ending_a_justice":
			play_bgm(THEME_BGM)
			play_ambience(ATMOSPHERE_DIR + "rain_window.wav")
		"ending_b_grey_deal":
			play_bgm(INVESTIGATION_BGM)
			play_ambience("")
		"ending_c_memory_rebirth":
			stop_bgm()
			play_ambience("")

func get_erosion_cue(value: int, echo_allowed: bool) -> String:
	var cue := "erosion_stable"
	if value >= 85:
		cue = "erosion_echo" if echo_allowed else "erosion_critical"
	elif value >= 60:
		cue = "erosion_distance"
	elif value >= 30:
		cue = "erosion_gap"
	return ATMOSPHERE_DIR + cue + ".wav"

func _on_erosion_increased(value: int) -> void:
	if _shutting_down:
		return
	_erosion_player.stream = load(get_erosion_cue(value, GameManager.decisions.get("echo_intrusion", "none") == "allowed"))
	_erosion_player.play()

func _exit_tree() -> void:
	release_playback()

func release_playback() -> void:
	_shutting_down = true
	if _ambience_tween:
		_ambience_tween.kill()
	for player in [_ambience_player, _ambience_tail, _erosion_player]:
		player.stop()
		player.stream = null
	stop_bgm(false)
	_bgm_player.stream = null
	_bgm_player_2.stream = null
	for player in _sfx_players:
		player.stop()
		player.stream = null

func play_bgm(path: String, crossfade: bool = true) -> void:
	if _shutting_down:
		return
	var bus := CLUB_BEHIND_DOOR_BUS if _club_behind_door and path == CLUB_BGM else &"Music"
	if path == _current_bgm and _bgm_player.playing:
		_bgm_player.bus = bus
		_mix_auction_layer(bus == CLUB_BEHIND_DOOR_BUS)
		return

	var stream := load(path) as AudioStream
	if stream == null:
		push_warning("AudioManager: Cannot load BGM '%s'" % path)
		return
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	_current_bgm = path
	if _bgm_tween:
		_bgm_tween.kill()
	_bgm_player_2.stop()

	if crossfade and _bgm_player.playing:
		# Swap immediately: a newer request can cancel the old fade safely.
		var temp := _bgm_player
		_bgm_player = _bgm_player_2
		_bgm_player_2 = temp
		_bgm_player.bus = bus
		_bgm_player.stream = stream
		_bgm_player.volume_db = -80.0
		_bgm_player.play()
		_bgm_tween = create_tween().set_parallel(true)
		_bgm_tween.tween_property(_bgm_player_2, "volume_db", -80.0, 1.0)
		_bgm_tween.tween_property(_bgm_player, "volume_db", 0.0, 1.0)
		_bgm_tween.chain().tween_callback(_bgm_player_2.stop)
	else:
		_bgm_player.bus = bus
		_bgm_player.stream = stream
		_bgm_player.volume_db = 0.0
		_bgm_player.play()
	_mix_auction_layer(bus == CLUB_BEHIND_DOOR_BUS)

func stop_bgm(fade: bool = true) -> void:
	_mix_auction_layer(false)
	_current_bgm = ""
	if _bgm_tween:
		_bgm_tween.kill()
	_bgm_player_2.stop()
	if fade:
		_bgm_tween = create_tween()
		_bgm_tween.tween_property(_bgm_player, "volume_db", -80.0, 1.0)
		_bgm_tween.tween_callback(_bgm_player.stop)
	else:
		_bgm_player.stop()

func play_sfx(path: String) -> void:
	if _shutting_down:
		return
	if is_zero_approx(sfx_volume):
		return
	# Closely spaced replays must not turn the three pump beats into a different signal.
	if path == SAMPLE_PREVIEW:
		for active in _sfx_players:
			if active.playing and active.stream.resource_path == path:
				return
	var stream := load(path) as AudioStream
	if stream == null:
		return

	for player in _sfx_players:
		if not player.playing:
			player.stream = stream
			player.volume_db = -14.0
			player.play()
			return

	# All players busy, use the first one
	_sfx_players[0].stream = stream
	_sfx_players[0].volume_db = -14.0
	_sfx_players[0].play()

func play_optional_sfx(path: String) -> void:
	if not is_runtime_audio_ready(path):
		return
	play_sfx(path)

func is_runtime_audio_ready(path: String) -> bool:
	if path.is_empty():
		return false
	# Exported audio may only exist through an imported-resource remap.
	if not FileAccess.file_exists(path):
		return ResourceLoader.exists(path, "AudioStream")
	if path.get_extension().to_lower() == "ogg":
		var file := FileAccess.open(path, FileAccess.READ)
		# Even the first Vorbis identification page needs at least 58 bytes.
		if file == null or file.get_length() < 58:
			return false
		var signature := file.get_buffer(4).get_string_from_ascii()
		# This is only a header guard; playback still uses Godot's decoder.
		return signature == "OggS" and file.get_8() == 0
	return ResourceLoader.exists(path)

func set_bgm_volume(vol: float, smooth := false) -> void:
	bgm_volume = clampf(vol, 0.0, 1.0)
	_set_bus_gain("Music", bgm_volume, smooth)

func set_sfx_volume(vol: float, smooth := false) -> void:
	sfx_volume = clampf(vol, 0.0, 1.0)
	_set_bus_gain("Effects", sfx_volume, smooth)

func _set_bus_gain(bus_name: String, gain: float, smooth: bool) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus < 0:
		return
	if _volume_tweens.has(bus_name):
		_volume_tweens[bus_name].kill()
	var target := linear_to_db(maxf(gain, 0.0001))
	AudioServer.set_bus_mute(bus, gain <= 0.0)
	if not smooth or gain <= 0.0:
		AudioServer.set_bus_volume_db(bus, target)
		return
	var ramp := create_tween()
	_volume_tweens[bus_name] = ramp
	ramp.tween_method(func(db: float): AudioServer.set_bus_volume_db(bus, db), AudioServer.get_bus_volume_db(bus), target, 0.12)

func _on_game_state_changed(state: String) -> void:
	# Separate mix bus preserves the user's volume during crossfades and dialogue.
	if state == "paused":
		return
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("MusicContext"), -5.0 if state == "dialogue" else 0.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Ambience"), -4.0 if state == "dialogue" else 0.0)
