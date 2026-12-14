extends Node
## SaveManager - Cross-platform save/load system using user:// path.

const SAVE_DIR := "user://saves/"
const SAVE_EXTENSION := ".sav"
const MAX_SAVE_SLOTS := 3

signal save_completed(slot: int)
signal load_completed(slot: int)
signal save_failed(slot: int, error: String)
signal restore_failed(message: String)

var reading_settings := {"font_step": 0, "speed": 1}
const READING_SETTINGS_PATH := "user://reading.cfg"

func set_reading_setting(key: String, value: int) -> void:
	if key not in reading_settings:
		return
	reading_settings[key] = clampi(value, 0, 2 if key == "font_step" else 3)
	var config := ConfigFile.new()
	for setting in reading_settings:
		config.set_value("reading", setting, reading_settings[setting])
	var error := config.save(READING_SETTINGS_PATH)
	if error != OK:
		push_warning("Unable to save reading settings: " + str(error))

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(READING_SETTINGS_PATH) == OK:
		for key in reading_settings:
			var value: Variant = config.get_value("reading", key, reading_settings[key])
			if value is int:
				reading_settings[key] = clampi(value, 0, 2 if key == "font_step" else 3)
	# Ensure save directory exists
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)

# Autosaves use a separate slot and never replace the three manual saves.
const AUTO_SAVE_SLOT := 0
var save_directory := SAVE_DIR
var autosave_enabled := not "--script" in OS.get_cmdline_args()
var _restoring := false
var pending_dialogue: Dictionary = {}

func restore_game(slot: int) -> void:
	if _restoring or SceneManager.is_transitioning():
		return
	_restoring = true
	var previous := GameManager.get_save_data()
	var previous_dialogue := pending_dialogue.duplicate(true)
	var previous_state: int = GameManager.current_state
	if not load_game(slot):
		_restoring = false
		restore_failed.emit("無法讀取這個存檔，請選其他位置；目前進度未改動。")
		return
	# The autoload survives the scene swap; the departing UI must not await it.
	if not await SceneManager.change_scene(GameManager.current_location):
		GameManager.load_save_data(previous)
		pending_dialogue = previous_dialogue
		GameManager.set_state(previous_state)
		restore_failed.emit("場景開啟失敗，請重試；原進度保留。")
	_restoring = false

func has_any_save() -> bool:
	for slot in range(MAX_SAVE_SLOTS + 1):
		if has_save(slot):
			return true
	return false

func save_game(slot: int) -> bool:
	if slot < 1 or GameManager.current_state not in [GameManager.GameState.PLAYING, GameManager.GameState.DIALOGUE] or SceneManager.is_transitioning():
		save_failed.emit(slot, "請等目前對話或操作結束後再存檔。")
		return false
	return _write_save(slot, "手動存檔")

func save_checkpoint(context: String) -> bool:
	if not autosave_enabled:
		return false
	return _write_save(AUTO_SAVE_SLOT, context + "開始前")

func _write_save(slot: int, context: String) -> bool:
	var save_data := {
		"version": 1,
		"timestamp": Time.get_datetime_string_from_system(),
		"context": context,
		"game_data": GameManager.get_save_data()
	}
	if slot != AUTO_SAVE_SLOT and GameManager.current_state == GameManager.GameState.DIALOGUE:
		var dialogue := get_tree().get_first_node_in_group("dialogue_system")
		if dialogue == null or dialogue.get_snapshot().is_empty():
			return false
		save_data["dialogue"] = dialogue.get_snapshot()
		save_data.context = "手動存檔・對話中（從目前這頁繼續）"
	DirAccess.make_dir_recursive_absolute(save_directory)
	var save_path := _get_save_path(slot)
	var temporary := save_path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		save_failed.emit(slot, "無法寫入存檔；原存檔保留。")
		return false
	file.store_var(save_data)
	file.flush()
	var error := file.get_error()
	file.close()
	if error == OK:
		error = DirAccess.rename_absolute(temporary, save_path)
	if error != OK:
		save_failed.emit(slot, "存檔未完成；原存檔保留，請檢查磁碟空間與權限。")
		return false
	save_completed.emit(slot)
	return true

func _read_save(slot: int) -> Dictionary:
	var file := FileAccess.open(_get_save_path(slot), FileAccess.READ)
	if file == null:
		return {}
	var saved: Variant = file.get_var()
	file.close()
	if not saved is Dictionary or not saved.get("game_data") is Dictionary:
		return {}
	if saved.get("version", 1) != 1:
		return {}
	var data: Dictionary = saved.game_data
	if not _valid_dialogue_snapshot(saved.get("dialogue", {})):
		return {}
	if not data.get("current_location", "detective_office") is String or data.get("current_location", "detective_office") not in SceneManager.scene_paths:
		return {}
	if data.get("current_chapter", 1) not in [1, 2, 3]:
		return {}
	for key in ["decisions", "character_affinity", "dialogue_flags"]:
		if not data.get(key, {}) is Dictionary:
			return {}
	var origins: Variant = data.get("evidence_origins", {})
	if not origins is Dictionary:
		return {}
	for evidence_id in origins:
		var origin: Variant = origins[evidence_id]
		if not evidence_id is String or not origin is Dictionary:
			return {}
		if not origin.get("corroboration", []) is Array:
			return {}
		for entry in [origin] + origin.get("corroboration", []):
			if not entry is Dictionary or not entry.get("chapter") is int or entry.chapter not in [1, 2, 3]:
				return {}
			if not entry.get("location") is String or not entry.get("source") is String:
				return {}
	for key in ["collected_evidence", "evidence_connections"]:
		if not data.get(key, []) is Array:
			return {}
	for key in data.get("decisions", {}):
		if key in GameManager.DEFAULT_DECISIONS and typeof(data.decisions[key]) != typeof(GameManager.DEFAULT_DECISIONS[key]):
			return {}
	for value in data.get("dialogue_flags", {}).values():
		if not value is bool:
			return {}
	for value in data.get("character_affinity", {}).values():
		if not (value is int or value is float):
			return {}
	for evidence in data.get("collected_evidence", []):
		if not evidence is String:
			return {}
	for connection in data.get("evidence_connections", []):
		if not connection is Dictionary or not connection.get("from") is String or not connection.get("to") is String:
			return {}
	for key in ["action_points", "eagle_eye_energy"]:
		if not (data.get(key, 0) is int or data.get(key, 0) is float):
			return {}
	return saved

func load_game(slot: int) -> bool:
	var saved := _read_save(slot)
	if saved.is_empty():
		return false
	GameManager.load_save_data(saved.game_data)
	pending_dialogue = saved.get("dialogue", {}).duplicate(true)
	load_completed.emit(slot)
	return true

func _valid_dialogue_snapshot(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	if value.is_empty():
		return true
	if not value.get("entries") is Array or not value.get("pages") is Array or not value.get("index") is int or not value.get("page") is int:
		return false
	if value.index < 0 or value.index >= value.entries.size() or value.page < 0 or value.page >= value.pages.size():
		return false
	for entry in value.entries:
		if not entry is Dictionary or not entry.get("text", "") is String or not entry.get("choices", []) is Array:
			return false
		for choice in entry.get("choices", []):
			if not choice is Dictionary:
				return false
	for page in value.pages:
		if not page is String:
			return false
	if value.has("recorded_chars"):
		if not value.recorded_chars is int or value.recorded_chars < 0 or value.recorded_chars > "".join(value.pages.slice(value.page)).length():
			return false
	if value.get("ending", "") not in ["", "ending_a_justice", "ending_b_grey_deal", "ending_c_memory_rebirth"]:
		return false
	if not value.get("recorded", false) is bool or not value.get("reading_hint", false) is bool or not value.get("cg", "") is String or not value.get("cg_mode", 0) is int:
		return false
	return value.get("cg", "") == "" or str(value.cg).begins_with("res://assets/sprites/")

func has_save(slot: int) -> bool:
	return FileAccess.file_exists(_get_save_path(slot))

func get_save_info(slot: int) -> Dictionary:
	var saved := _read_save(slot)
	if saved.is_empty():
		return {}
	return {
		"timestamp": str(saved.get("timestamp", "未知時間")),
		"chapter": saved.game_data.get("current_chapter", 1),
		"location": saved.game_data.get("current_location", "detective_office"),
		"context": str(saved.get("context", "舊版存檔"))
	}

func delete_save(slot: int) -> void:
	var save_path := _get_save_path(slot)
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)

func _get_save_path(slot: int) -> String:
	return save_directory + "save_slot_%d%s" % [slot, SAVE_EXTENSION]
