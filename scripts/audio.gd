extends Node
## Tiny audio manager: looping forest ambience + a small pool of one-shot SFX.
## Sound on/off is remembered in user://settings.cfg.

const SOUND_FILES := {
	"ambience": "res://assets/audio/ambience.wav",
	"click": "res://assets/audio/click.wav",
	"hide": "res://assets/audio/hide.wav",
	"rustle": "res://assets/audio/rustle.wav",
	"suspect": "res://assets/audio/suspect.wav",
	"alert": "res://assets/audio/alert.wav",
	"caught": "res://assets/audio/caught.wav",
	"win": "res://assets/audio/win.wav",
	"start": "res://assets/audio/start.wav",
	"rescue": "res://assets/audio/rescue.wav",
	"fail": "res://assets/audio/fail.wav",
	"pickup": "res://assets/audio/pickup.wav",
	"spore": "res://assets/audio/spore.wav",
}
const POOL_SIZE := 6
const SETTINGS_PATH := "user://settings.cfg"

var enabled := true
var _streams := {}
var _ambience: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer] = []
var _pool_index := 0


func _ready() -> void:
	for sound_name in SOUND_FILES:
		var path: String = SOUND_FILES[sound_name]
		if ResourceLoader.exists(path):
			var res = load(path)
			if res != null:
				_streams[sound_name] = res

	_load_settings()
	_apply_mute()

	_ambience = AudioStreamPlayer.new()
	_ambience.name = "Ambience"
	add_child(_ambience)
	var amb = _streams.get("ambience")
	if amb is AudioStreamWAV:
		amb.loop_mode = AudioStreamWAV.LOOP_FORWARD
		amb.loop_begin = 0
		amb.loop_end = int(amb.get_length() * float(amb.mix_rate))
	_ambience.stream = amb
	_ambience.volume_db = -9.0
	if _ambience.stream != null:
		_ambience.play()

	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "Sfx%d" % i
		add_child(p)
		_pool.append(p)


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		enabled = bool(cfg.get_value("audio", "enabled", true))


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "enabled", enabled)
	cfg.save(SETTINGS_PATH)


func _apply_mute() -> void:
	var master := AudioServer.get_bus_index("Master")
	if master >= 0:
		AudioServer.set_bus_mute(master, not enabled)


func set_enabled(value: bool) -> void:
	enabled = value
	_apply_mute()
	_save_settings()


func toggle() -> bool:
	set_enabled(not enabled)
	return enabled


func play(sound_name: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not enabled:
		return
	var stream = _streams.get(sound_name)
	if stream == null or _pool.is_empty():
		return
	var player := _pool[_pool_index]
	_pool_index = (_pool_index + 1) % _pool.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()
