extends Node2D
## Main game controller: title menu, round timer, sound cues, gatherer coordination,
## rescue-basket objective and MENU / PLAYING / PAUSED / WON / LOST flow.

enum State { MENU, PLAYING, PAUSED, WON, LOST }

const GAMEPLAY_SETTINGS_PATH := "user://gameplay_settings.cfg"

const DEFAULT_SPORE_COOLDOWN := 20.0
const DEFAULT_RESCUE_COOLDOWN := 7.0
const DEFAULT_SPORE_STUN := 7.0
const DEFAULT_ROUND_SECONDS := 180.0
const DEFAULT_TOTAL_MUSHROOMS := 12
const DEFAULT_MIN_RESCUE_PERCENT := 100

const SPAWN_POS := Vector2(640, 640)
const RESCUE_TIME := 1.7
const INTERACT_RADIUS := 78.0
const WILD_SPAWN_BOUNDS := Rect2(70.0, 118.0, 1140.0, 548.0)
const SPORE_RADIUS := 75.0
const MushroomScript := preload("res://scripts/mushroom.gd")
const GathererScript := preload("res://scripts/gatherer.gd")
const BasketScript := preload("res://scripts/basket.gd")
const WildMushroomScript := preload("res://scripts/wild_mushroom.gd")
const SmokeCloudScript := preload("res://scripts/smoke_cloud.gd")

## One basket per picker (same order as GATHERER_CONFIGS): every basket starts
## empty and only receives mushrooms collected by its assigned picker.
const BASKET_POSITIONS: Array[Vector2] = [
	Vector2(300, 540),   # Машик
	Vector2(1080, 335),  # Папушка
	Vector2(420, 235),   # Друг Папушки
]

const GATHERER_CONFIGS: Array = [
	{
		"name": "Машик",
		"sprite": "mashik",
		"body": Color("8f4b6f"),
		"hat": Color("4e9a5a"),
		"speed": 78.0,
		"seen_verb": "заметила",
		"pick_verb": "сорвала",
		"route": [
			Vector2(110, 440), Vector2(310, 450), Vector2(500, 360),
			Vector2(480, 450), Vector2(470, 600), Vector2(350, 640), Vector2(130, 570),
		],
	},
	{
		"name": "Папушка",
		"sprite": "papushka",
		"body": Color("3c6f8f"),
		"hat": Color("8f5a35"),
		"speed": 86.0,
		"seen_verb": "заметил",
		"pick_verb": "сорвал",
		"route": [
			Vector2(750, 200), Vector2(1050, 160), Vector2(1190, 340),
			Vector2(1120, 430), Vector2(950, 410), Vector2(790, 435),
			Vector2(830, 380), Vector2(760, 280), Vector2(740, 220),
		],
	},
	{
		"name": "Друг Папушки",
		"sprite": "drug_papushki",
		"body": Color("8f3f3a"),
		"hat": Color("3f7a52"),
		"speed": 92.0,
		"seen_verb": "заметил",
		"pick_verb": "сорвал",
		"route": [
			Vector2(180, 180), Vector2(420, 150), Vector2(560, 180),
			Vector2(700, 180), Vector2(880, 150), Vector2(1050, 280),
			Vector2(1040, 390), Vector2(870, 470), Vector2(640, 520),
			Vector2(400, 520), Vector2(260, 430), Vector2(160, 330),
		],
	},
]

# Configurable gameplay settings (persisted in user://gameplay_settings.cfg).
var spore_cooldown_max := DEFAULT_SPORE_COOLDOWN
var rescue_cooldown_max := DEFAULT_RESCUE_COOLDOWN
var spore_stun_duration := DEFAULT_SPORE_STUN
var round_seconds := DEFAULT_ROUND_SECONDS
var total_mushrooms := DEFAULT_TOTAL_MUSHROOMS
var min_rescue_percent := DEFAULT_MIN_RESCUE_PERCENT

var state: State = State.MENU
var time_left := DEFAULT_ROUND_SECONDS
var lose_reason := ""
var max_suspicion := 0.0
var max_grab := 0.0
var spotted_count := 0

var forest
var mushroom
var hud
var menu
var audio
var touch
var touch_ui_active := false
var touch_rescue_held := false
var gatherers: Array = []
var baskets: Array = []
var wild_mushrooms: Array = []

var rescued_count := 0
var total_friends := DEFAULT_TOTAL_MUSHROOMS
var rescue_cooldown := 0.0
var spore_cooldown := 0.0
var nearest_basket = null
var toast_text := ""
var toast_time := 0.0

var _route_points: Array = []
var _rng := RandomNumberGenerator.new()
var _suspect_cd := 0.0
var _noise_cd := 0.0

@onready var entities: Node2D = $Entities


func _ready() -> void:
	_rng.randomize()
	_load_settings()
	forest = $Forest
	hud = $HUD/HUDView
	menu = $Menu/MenuView
	audio = $Audio
	touch = $TouchControls/TouchView
	hud.game = self
	menu.set_game(self)
	touch.set_game(self)
	touch_ui_active = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	touch.set_active(touch_ui_active)
	RenderingServer.set_default_clear_color(Color("172b21"))
	_spawn_world()
	get_viewport().size_changed.connect(_update_world_layout)
	_update_world_layout()
	go_to_menu()


func _update_world_layout() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var offset := Vector2(
		maxf(0.0, (vp.x - 1280.0) * 0.5),
		maxf(0.0, (vp.y - 720.0) * 0.5)
	)
	if forest != null:
		forest.position = offset
		if forest.has_method("set_viewport_background"):
			forest.set_viewport_background(vp)
	if entities != null:
		entities.position = offset
	if hud != null:
		hud.queue_redraw()
	if touch != null:
		touch.queue_redraw()


func set_touch_ui_active(value: bool) -> void:
	touch_ui_active = value
	if touch != null:
		touch.set_active(value)
	if hud != null:
		hud.queue_redraw()


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(GAMEPLAY_SETTINGS_PATH) != OK:
		return
	spore_cooldown_max = clampf(float(cfg.get_value("gameplay", "spore_cooldown_max", DEFAULT_SPORE_COOLDOWN)), 5.0, 60.0)
	rescue_cooldown_max = clampf(float(cfg.get_value("gameplay", "rescue_cooldown_max", DEFAULT_RESCUE_COOLDOWN)), 1.0, 20.0)
	spore_stun_duration = clampf(float(cfg.get_value("gameplay", "spore_stun_duration", DEFAULT_SPORE_STUN)), 1.0, 15.0)
	round_seconds = clampf(float(cfg.get_value("gameplay", "round_seconds", DEFAULT_ROUND_SECONDS)), 30.0, 600.0)
	total_mushrooms = clampi(int(cfg.get_value("gameplay", "total_mushrooms", DEFAULT_TOTAL_MUSHROOMS)), 1, 24)
	min_rescue_percent = clampi(int(cfg.get_value("gameplay", "min_rescue_percent", DEFAULT_MIN_RESCUE_PERCENT)), 5, 100)


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("gameplay", "spore_cooldown_max", spore_cooldown_max)
	cfg.set_value("gameplay", "rescue_cooldown_max", rescue_cooldown_max)
	cfg.set_value("gameplay", "spore_stun_duration", spore_stun_duration)
	cfg.set_value("gameplay", "round_seconds", round_seconds)
	cfg.set_value("gameplay", "total_mushrooms", total_mushrooms)
	cfg.set_value("gameplay", "min_rescue_percent", min_rescue_percent)
	cfg.save(GAMEPLAY_SETTINGS_PATH)


func get_gameplay_setting(prop: String) -> float:
	match prop:
		"spore_cooldown_max":
			return spore_cooldown_max
		"rescue_cooldown_max":
			return rescue_cooldown_max
		"spore_stun_duration":
			return spore_stun_duration
		"round_seconds":
			return round_seconds
		"total_mushrooms":
			return float(total_mushrooms)
		"min_rescue_percent":
			return float(min_rescue_percent)
	return 0.0


func set_gameplay_setting(prop: String, value: float) -> void:
	match prop:
		"spore_cooldown_max":
			spore_cooldown_max = clampf(value, 5.0, 60.0)
		"rescue_cooldown_max":
			rescue_cooldown_max = clampf(value, 1.0, 20.0)
		"spore_stun_duration":
			spore_stun_duration = clampf(value, 1.0, 15.0)
		"round_seconds":
			round_seconds = clampf(value, 30.0, 600.0)
		"total_mushrooms":
			total_mushrooms = clampi(int(round(value)), 1, 24)
		"min_rescue_percent":
			min_rescue_percent = clampi(int(round(value)), 5, 100)
	_save_settings()


func reset_gameplay_settings() -> void:
	spore_cooldown_max = DEFAULT_SPORE_COOLDOWN
	rescue_cooldown_max = DEFAULT_RESCUE_COOLDOWN
	spore_stun_duration = DEFAULT_SPORE_STUN
	round_seconds = DEFAULT_ROUND_SECONDS
	total_mushrooms = DEFAULT_TOTAL_MUSHROOMS
	min_rescue_percent = DEFAULT_MIN_RESCUE_PERCENT
	_save_settings()


func required_rescues() -> int:
	if total_friends <= 0:
		return 0
	var req := int(ceil(float(total_friends) * float(min_rescue_percent) / 100.0))
	return clampi(req, 1, total_friends)


func _spawn_world() -> void:
	_route_points.clear()
	for cfg in GATHERER_CONFIGS:
		for pt in cfg["route"]:
			_route_points.append(pt)

	# One empty basket per picker, permanently assigned to that picker.
	for i in range(BASKET_POSITIONS.size()):
		var b = BasketScript.new()
		b.name = "Basket_%s" % str(GATHERER_CONFIGS[i]["name"]).replace(" ", "_")
		b.position = BASKET_POSITIONS[i]
		b.owner_index = i
		b.owner_name = str(GATHERER_CONFIGS[i]["name"])
		b.owner_color = GATHERER_CONFIGS[i]["hat"]
		entities.add_child(b)
		baskets.append(b)

	mushroom = MushroomScript.new()
	mushroom.name = "Mushroom"
	mushroom.position = SPAWN_POS
	mushroom.forest = forest
	mushroom.game = self
	entities.add_child(mushroom)

	for gi in range(GATHERER_CONFIGS.size()):
		var cfg = GATHERER_CONFIGS[gi]
		var g = GathererScript.new()
		g.name = "Gatherer_%s" % str(cfg["name"]).replace(" ", "_")
		g.picker_name = cfg["name"]
		g.sprite_key = cfg["sprite"]
		g.body_color = cfg["body"]
		g.hat_color = cfg["hat"]
		g.base_speed = cfg["speed"]
		g.seen_verb = cfg["seen_verb"]
		g.pick_verb = cfg["pick_verb"]
		g.owner_index = gi
		g.patrol_points = PackedVector2Array(cfg["route"])
		g.position = cfg["route"][0]
		g.forest = forest
		g.game = self
		g.mushroom = mushroom
		entities.add_child(g)
		gatherers.append(g)

	total_friends = total_mushrooms


func _reset_entities() -> void:
	if mushroom != null:
		mushroom.reset_to(SPAWN_POS)
	for b in baskets:
		if b != null:
			b.reset_basket()
	rescued_count = 0
	total_friends = total_mushrooms
	rescue_cooldown = 0.0
	spore_cooldown = 0.0
	touch_rescue_held = false
	if touch != null:
		touch.release_inputs()
	nearest_basket = null
	toast_text = ""
	toast_time = 0.0
	for g in gatherers:
		if g.mushroom == null:
			g.mushroom = mushroom
		g.reset_state()
	_spawn_initial_wild_mushrooms()


func _begin_round() -> void:
	_reset_entities()
	state = State.PLAYING
	time_left = round_seconds
	max_suspicion = 0.0
	max_grab = 0.0
	spotted_count = 0
	lose_reason = ""
	_suspect_cd = 0.0
	_noise_cd = 0.0
	hud.visible = true
	menu.hide_all()
	if audio != null:
		audio.play("start", -4.0)
	if hud != null:
		hud.queue_redraw()


func start_game() -> void:
	if state != State.MENU:
		return
	_begin_round()


func restart_game() -> void:
	_begin_round()


func resume_game() -> void:
	if state != State.PAUSED:
		return
	state = State.PLAYING
	hud.visible = true
	menu.hide_all()
	hud.queue_redraw()


func toggle_pause() -> void:
	if state == State.PLAYING:
		state = State.PAUSED
		menu.show_mode("pause")
	elif state == State.PAUSED:
		resume_game()


func go_to_menu() -> void:
	state = State.MENU
	_reset_entities()
	time_left = round_seconds
	max_suspicion = 0.0
	max_grab = 0.0
	spotted_count = 0
	lose_reason = ""
	if hud != null:
		hud.visible = false
	menu.show_mode("menu")


func toggle_sound() -> void:
	if audio == null:
		return
	audio.toggle()
	if menu != null:
		menu.refresh_sound()
	if audio.enabled:
		audio.play("click", -5.0)


func is_being_chased() -> bool:
	for g in gatherers:
		if g.state == "CHASE":
			return true
	return false


func _find_nearby_basket():
	if mushroom == null:
		return null
	var best = null
	var best_dist := INTERACT_RADIUS
	for b in baskets:
		if b == null or b.mushroom_count <= 0:
			continue
		var d: float = mushroom.position.distance_to(b.position)
		if d <= best_dist:
			best_dist = d
			best = b
	return best


func get_nearby_basket():
	if state != State.PLAYING:
		return null
	if nearest_basket == null or not is_instance_valid(nearest_basket) or nearest_basket.mushroom_count <= 0:
		return null
	return nearest_basket


func _process(delta: float) -> void:
	_suspect_cd = maxf(0.0, _suspect_cd - delta)
	_noise_cd = maxf(0.0, _noise_cd - delta)
	if toast_time > 0.0:
		toast_time = maxf(0.0, toast_time - delta)
	if state == State.PLAYING:
		time_left = maxf(0.0, time_left - delta)
		rescue_cooldown = maxf(0.0, rescue_cooldown - delta)
		spore_cooldown = maxf(0.0, spore_cooldown - delta)
		_update_spore_clouds()
		var alert := 0.0
		var grab := 0.0
		for g in gatherers:
			grab = maxf(grab, g.grab_progress)
			if g.state == "CHASE":
				alert = 1.0
			elif g.state == "SUSPICIOUS":
				alert = maxf(alert, maxf(g.suspicion, 0.4))
			elif g.state == "INVESTIGATE" or g.state == "SEARCH":
				alert = maxf(alert, maxf(g.suspicion, 0.28))
			else:
				alert = maxf(alert, g.suspicion)
		max_suspicion = alert
		max_grab = grab
		if time_left <= 0.0:
			_timeout_fail()
		else:
			_update_rescue(delta)
	if hud != null and hud.visible:
		hud.queue_redraw()


func _update_rescue(delta: float) -> void:
	nearest_basket = _find_nearby_basket()
	var holding: bool = rescue_cooldown <= 0.0 and (Input.is_key_pressed(KEY_E) or touch_rescue_held) and mushroom != null and not mushroom.is_moving
	for b in baskets:
		if b == null or b.mushroom_count <= 0:
			continue
		if b == nearest_basket and holding:
			b.rescue_progress = minf(1.0, b.rescue_progress + delta / RESCUE_TIME)
			if b.rescue_progress >= 1.0:
				_rescue_basket(b)
				if state != State.PLAYING:
					return
		else:
			b.rescue_progress = maxf(0.0, b.rescue_progress - delta * 1.8)


func _rescue_basket(b) -> void:
	if b == null or b.mushroom_count <= 0:
		return
	b.remove_mushroom()
	rescued_count += 1
	rescue_cooldown = rescue_cooldown_max
	nearest_basket = null
	if audio != null:
		audio.play("rescue", -3.0)
	# The freed mushroom simply leaves the game — nothing is spawned back on the map.
	var left := maxi(required_rescues() - rescued_count, 0)
	toast_time = 2.4
	if left > 0:
		toast_text = "Грибок спасён! Осталось спасти до цели: %d" % left
	else:
		toast_text = "Цель по спасению достигнута!"
	if rescued_count >= required_rescues():
		_finish_win()


func _spawn_initial_wild_mushrooms() -> void:
	_clear_wild_mushrooms()
	for i in range(total_mushrooms):
		_spawn_wild_mushroom()


func _clear_wild_mushrooms() -> void:
	for m in wild_mushrooms:
		if is_instance_valid(m):
			m.queue_free()
	wild_mushrooms.clear()


func _spawn_wild_mushroom():
	var m = WildMushroomScript.new()
	m.position = _pick_wild_spawn_position()
	entities.add_child(m)
	wild_mushrooms.append(m)
	return m


func _pick_wild_spawn_position() -> Vector2:
	for attempt in range(180):
		var p: Vector2
		if not _route_points.is_empty():
			# Scatter near patrol paths so every mushroom is eventually noticed.
			var anchor: Vector2 = _route_points[_rng.randi_range(0, _route_points.size() - 1)]
			var ang := _rng.randf_range(0.0, TAU)
			var dist := _rng.randf_range(20.0, 95.0)
			p = anchor + Vector2(cos(ang), sin(ang)) * dist
		else:
			p = Vector2(
				_rng.randf_range(WILD_SPAWN_BOUNDS.position.x, WILD_SPAWN_BOUNDS.end.x),
				_rng.randf_range(WILD_SPAWN_BOUNDS.position.y, WILD_SPAWN_BOUNDS.end.y)
			)
		p.x = clampf(p.x, WILD_SPAWN_BOUNDS.position.x, WILD_SPAWN_BOUNDS.end.x)
		p.y = clampf(p.y, WILD_SPAWN_BOUNDS.position.y, WILD_SPAWN_BOUNDS.end.y)
		var ok := true
		for t in forest.get_trees():
			var tc: Vector2 = t["pos"]
			if p.distance_to(tc) < float(t["r"]) * 0.80 + 24.0:
				ok = false
				break
		if ok and forest.is_in_bush(p):
			ok = false
		if ok:
			for m in wild_mushrooms:
				if is_instance_valid(m):
					var mp: Vector2 = m.position
					if p.distance_to(mp) < 68.0:
						ok = false
						break
		if ok:
			for b in baskets:
				var bp: Vector2 = b.position
				if p.distance_to(bp) < 82.0:
					ok = false
					break
		if ok and p.distance_to(SPAWN_POS) < 110.0:
			ok = false
		if ok and mushroom != null:
			var mp2: Vector2 = mushroom.position
			if p.distance_to(mp2) < 75.0:
				ok = false
		if ok:
			for g in gatherers:
				var gp: Vector2 = g.position
				if p.distance_to(gp) < 95.0:
					ok = false
					break
		if ok:
			return p
	return Vector2(_rng.randf_range(120.0, 1160.0), _rng.randf_range(150.0, 620.0))


func collect_wild_mushroom(node, gatherer) -> void:
	if node == null or not is_instance_valid(node) or node.collected:
		return
	node.collected = true
	wild_mushrooms.erase(node)
	node.queue_free()
	# Deposit the mushroom straight into the picker's own basket.
	if gatherer != null and is_instance_valid(gatherer):
		var idx: int = gatherer.owner_index
		if idx >= 0 and idx < baskets.size():
			baskets[idx].add_mushroom(1)
	if audio != null:
		audio.play("pickup", -7.0, randf_range(0.92, 1.1))


func _finish_win() -> void:
	if state != State.PLAYING:
		return
	state = State.WON
	nearest_basket = null
	if audio != null:
		audio.play("win", -1.0)
	var elapsed := int(round(maxf(0.0, round_seconds - time_left)))
	if hud != null:
		hud.queue_redraw()
	menu.show_mode("won", {
		"seconds": elapsed,
		"spotted": spotted_count,
		"rescued": rescued_count,
		"total": total_friends,
		"required": required_rescues(),
		"all_rescued": rescued_count >= total_friends,
	})


func _timeout_fail() -> void:
	if state != State.PLAYING:
		return
	state = State.LOST
	nearest_basket = null
	var need := required_rescues()
	if need >= total_friends:
		lose_reason = "Закат наступил, а %d из %d грибков так и не были спасены." % [total_friends - rescued_count, total_friends]
	else:
		lose_reason = "Закат наступил, а спасено только %d из %d грибков (нужно минимум %d)." % [rescued_count, total_friends, need]
	max_suspicion = 0.0
	if audio != null:
		audio.play("fail", -2.0)
	if hud != null:
		hud.queue_redraw()
	menu.show_mode("lost", {
		"timeout": true,
		"reason": lose_reason,
		"seconds": int(round_seconds),
		"spotted": spotted_count,
		"rescued": rescued_count,
		"total": total_friends,
		"required": need,
	})


func lose(reason: String) -> void:
	if state != State.PLAYING:
		return
	state = State.LOST
	nearest_basket = null
	lose_reason = reason
	max_suspicion = 1.0
	if audio != null:
		audio.play("caught", -1.0)
	if hud != null:
		hud.queue_redraw()
	menu.show_mode("lost", {
		"timeout": false,
		"reason": reason,
		"seconds": int(round(round_seconds - time_left)),
		"spotted": spotted_count,
		"rescued": rescued_count,
		"total": total_friends,
		"required": required_rescues(),
	})


func use_spore_ability() -> void:
	if state != State.PLAYING or spore_cooldown > 0.0 or mushroom == null:
		return
	spore_cooldown = spore_cooldown_max
	_spawn_spore_cloud(mushroom.position)
	if audio != null:
		audio.play("spore", -3.0)
	toast_time = 1.8
	toast_text = "Дым из спор висит в воздухе 3 сек!"


func _spawn_spore_cloud(pos: Vector2) -> void:
	if entities == null:
		return
	var cloud = SmokeCloudScript.new()
	cloud.name = "SporeSmoke"
	cloud.position = pos
	entities.add_child(cloud)


func _update_spore_clouds() -> void:
	# Any picker passing through a lingering cloud gets stunned once per cloud.
	var stun_secs := int(round(spore_stun_duration))
	for cloud in get_tree().get_nodes_in_group("spore_clouds"):
		if cloud == null or not is_instance_valid(cloud) or not cloud.active:
			continue
		var center: Vector2 = cloud.position
		for g in gatherers:
			if g.state == "STUNNED":
				continue
			if cloud.stunned_ids.has(g.get_instance_id()):
				continue
			if g.position.distance_to(center) <= SPORE_RADIUS:
				cloud.stunned_ids[g.get_instance_id()] = true
				g.stun(spore_stun_duration)
				toast_time = 2.2
				toast_text = "Дым из спор оглушил грибника на %d сек!" % stun_secs


func on_gatherer_suspicious(_g) -> void:
	if audio != null and _suspect_cd <= 0.0:
		audio.play("suspect", -5.0, randf_range(0.96, 1.06))
		_suspect_cd = 0.45


func on_gatherer_chase_started(g) -> void:
	spotted_count += 1
	if audio != null:
		audio.play("alert", -3.0)
	# One picker shouting alerts teammates within earshot.
	for other in gatherers:
		if other == g or other.state == "CHASE":
			continue
		if other.position.distance_to(g.position) <= 420.0:
			other.hear_call(g.last_seen_pos)


func on_gatherer_search(_g) -> void:
	pass


func emit_mushroom_noise(pos: Vector2, radius: float) -> void:
	if state != State.PLAYING:
		return
	var heard := false
	for g in gatherers:
		if g.state == "CHASE":
			continue
		if g.position.distance_to(pos) <= radius:
			if g.hear_noise(pos):
				heard = true
	if heard and audio != null and _noise_cd <= 0.0:
		audio.play("suspect", -7.0, randf_range(0.9, 1.0))
		_noise_cd = 1.1


func _unhandled_input(event: InputEvent) -> void:
	var kev := event as InputEventKey
	if kev == null:
		return
	if not kev.pressed or kev.echo:
		return
	var key: int = kev.keycode
	var vp := get_viewport()

	if key == KEY_M:
		if vp != null:
			vp.set_input_as_handled()
		toggle_sound()
		return

	if key == KEY_ESCAPE or key == KEY_P:
		if state == State.PLAYING or state == State.PAUSED:
			if vp != null:
				vp.set_input_as_handled()
			if audio != null and state == State.PLAYING:
				audio.play("click", -5.0)
			toggle_pause()
		return

	if key == KEY_R:
		if state != State.MENU:
			if vp != null:
				vp.set_input_as_handled()
			restart_game()
		return

	if (key == KEY_SPACE or key == KEY_Q) and state == State.PLAYING:
		if vp != null:
			vp.set_input_as_handled()
		use_spore_ability()
		return

	var accept := key == KEY_ENTER or key == KEY_KP_ENTER or key == KEY_SPACE
	if accept:
		if state == State.MENU:
			if vp != null:
				vp.set_input_as_handled()
			start_game()
		elif state == State.WON or state == State.LOST:
			if vp != null:
				vp.set_input_as_handled()
			restart_game()
