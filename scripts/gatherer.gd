extends Node2D
## A mushroom picker with a little more brain than before:
## PATROL -> SUSPICIOUS -> CHASE -> SEARCH (checks nearby bushes) / INVESTIGATE (noises & calls).

const PATROL_SPEED := 82.0
const CHASE_SPEED := 148.0
const VISION_RANGE := 240.0
const VISION_HALF_ANGLE := deg_to_rad(33.0)
const HIDDEN_DETECT_RADIUS := 55.0
const CATCH_RADIUS := 30.0
const GRAB_TIME_BUSH := 1.8
const GRAB_TIME_OUTSIDE := 0.15
const BODY_RADIUS := 16.0
const BOUNDS := Rect2(48.0, 108.0, 1184.0, 578.0)
const SPRITE_SCALE := 0.80
const SPRITE_BASE_Y := -51.2
const WILD_VISION_RANGE := 235.0
const WILD_VISION_HALF_ANGLE := deg_to_rad(34.0)
const WILD_PICK_RADIUS := 26.0
const WILD_RUN_MULT := 1.65
const WILD_COLLECT_TIMEOUT := 6.0
const TEA_DURATION := 5.0

var forest
var game
var mushroom

var picker_name := "Грибник"
var sprite_key := "mashik"
var seen_verb := "заметил"
var pick_verb := "сорвал"
var body_color := Color("6f4b8f")
var hat_color := Color("d9a23b")
var base_speed := PATROL_SPEED
var patrol_points := PackedVector2Array()
var patrol_index := 0

var state := "PATROL"  # PATROL / SUSPICIOUS / INVESTIGATE / SEARCH / CHASE
var facing := Vector2.RIGHT
var suspicion := 0.0
var grab_progress := 0.0
var last_seen_pos := Vector2.ZERO
var investigate_pos := Vector2.ZERO
var investigate_time_left := 0.0
var search_points: Array[Vector2] = []
var search_index := 0
var search_wait := 0.0
var search_time_left := 0.0
var chase_time_left := 0.0
var walk_time := 0.0
var moving := false
var look_pause := 0.0
var look_dir := 1.0
var look_phase := 0.0
var look_base_facing := Vector2.RIGHT

var owner_index := -1
var wild_target = null
var collect_time_left := 0.0

var tea_breaks_left := 0
var tea_cooldown := 0.0
var tea_time_left := 0.0
var drink_alcohol_next := false
var stun_time_left := 0.0

var _sprite: Sprite2D
var _badge: Label
var _cup_icon: Sprite2D
var _stun_icon: Sprite2D
var _bar_bg: ColorRect
var _bar_fill: ColorRect
var _anim_time := 0.0
var _start_pos := Vector2.ZERO
var _start_facing := Vector2.RIGHT
var _was_seen := false


func _ready() -> void:
	add_to_group("gatherers")
	_start_pos = position
	if patrol_points.size() > 1:
		var to := patrol_points[1] - patrol_points[0]
		if to.length() > 0.01:
			facing = to.normalized()
	_start_facing = facing
	if game != null and game.mushroom != null:
		last_seen_pos = game.mushroom.position

	_sprite = Sprite2D.new()
	_sprite.name = "Body"
	_sprite.texture = load("res://assets/sprites/picker_%s.svg" % sprite_key)
	_sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	_sprite.position = Vector2(0.0, SPRITE_BASE_Y)
	add_child(_sprite)

	_badge = Label.new()
	_badge.name = "Badge"
	_badge.text = ""
	_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_badge.position = Vector2(-24.0, -138.0)
	_badge.size = Vector2(48.0, 40.0)
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.add_theme_font_size_override("font_size", 28)
	_badge.add_theme_constant_override("outline_size", 9)
	_badge.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.07, 0.96))
	_badge.add_theme_color_override("font_color", Color("ffd166"))
	add_child(_badge)

	_bar_bg = ColorRect.new()
	_bar_bg.name = "SuspicionBg"
	_bar_bg.color = Color(0.0, 0.0, 0.0, 0.55)
	_bar_bg.position = Vector2(-20.0, -102.0)
	_bar_bg.size = Vector2(40.0, 6.0)
	_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bar_bg)

	_bar_fill = ColorRect.new()
	_bar_fill.name = "SuspicionFill"
	_bar_fill.color = Color("ffd166")
	_bar_fill.position = Vector2(-20.0, -102.0)
	_bar_fill.size = Vector2(0.0, 6.0)
	_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bar_fill)
	_bar_bg.visible = false
	_bar_fill.visible = false

	_cup_icon = Sprite2D.new()
	_cup_icon.name = "TeaCupIcon"
	_cup_icon.texture = load("res://assets/sprites/tea_cup.svg")
	_cup_icon.scale = Vector2(0.55, 0.55)
	_cup_icon.position = Vector2(0.0, -138.0)
	_cup_icon.visible = false
	add_child(_cup_icon)

	_stun_icon = Sprite2D.new()
	_stun_icon.name = "StunStarsIcon"
	_stun_icon.texture = load("res://assets/sprites/stun_stars.svg")
	_stun_icon.scale = Vector2(0.62, 0.62)
	_stun_icon.position = Vector2(0.0, -142.0)
	_stun_icon.visible = false
	add_child(_stun_icon)


func reset_state() -> void:
	position = _start_pos
	facing = _start_facing
	state = "PATROL"
	suspicion = 0.0
	grab_progress = 0.0
	patrol_index = 0
	investigating_reset()
	search_points.clear()
	search_index = 0
	search_wait = 0.0
	search_time_left = 0.0
	chase_time_left = 0.0
	walk_time = 0.0
	moving = false
	look_pause = 0.0
	look_phase = 0.0
	look_base_facing = _start_facing
	_was_seen = false
	wild_target = null
	collect_time_left = 0.0
	tea_breaks_left = randi_range(1, 2)
	tea_cooldown = randf_range(8.0, 24.0)
	tea_time_left = 0.0
	drink_alcohol_next = false
	stun_time_left = 0.0
	_anim_time = 0.0
	if _cup_icon != null:
		_cup_icon.visible = false
	if _stun_icon != null:
		_stun_icon.visible = false
	if mushroom != null:
		last_seen_pos = mushroom.position
	if _sprite != null:
		_sprite.position = Vector2(0.0, SPRITE_BASE_Y)
		_sprite.rotation = 0.0
		_sprite.flip_h = false
		_sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_update_visuals(0.0)


func investigating_reset() -> void:
	investigate_pos = Vector2.ZERO
	investigate_time_left = 0.0


func _physics_process(delta: float) -> void:
	if forest == null or game == null or mushroom == null:
		return
	if game.state != game.State.PLAYING:
		moving = false
		_update_visuals(delta)
		return

	if state == "STUNNED":
		stun_time_left -= delta
		moving = false
		suspicion = 0.0
		grab_progress = 0.0
		if stun_time_left <= 0.0:
			stun_time_left = 0.0
			state = "PATROL"
			patrol_index = _nearest_patrol_index()
			look_pause = 0.45
			look_phase = 0.0
			look_base_facing = facing
		_was_seen = false
		_update_visuals(delta)
		return

	var sees := _can_see()
	var to_mushroom: Vector2 = mushroom.position - position
	var dist: float = to_mushroom.length()
	var prev_state := state

	if sees:
		last_seen_pos = mushroom.position
		if dist > 0.01:
			facing = facing.slerp(to_mushroom / dist, clampf(delta * (7.0 if state == "CHASE" else 5.5), 0.0, 1.0)).normalized()

		if state != "CHASE":
			if state != "SUSPICIOUS":
				state = "SUSPICIOUS"
				moving = false
				wild_target = null
				collect_time_left = 0.0
				tea_time_left = 0.0
				if game != null:
					game.on_gatherer_suspicious(self)
			var ref_range: float = HIDDEN_DETECT_RADIUS if mushroom.in_bush else VISION_RANGE
			var closeness: float = clampf(1.0 - dist / maxf(ref_range, 1.0), 0.0, 1.0)
			var rate: float = lerpf(0.9, 2.4, closeness)
			if mushroom.in_bush:
				# In a bush the hero is much harder to notice: it takes a while of close inspection.
				rate = 0.8
			suspicion = minf(1.0, suspicion + rate * delta)
			if suspicion >= 1.0:
				_start_chase()
	else:
		var decay := 0.4
		if state == "INVESTIGATE" or state == "SEARCH":
			decay = 0.22
		suspicion = maxf(0.0, suspicion - decay * delta)

	if state == "CHASE":
		suspicion = 1.0
		if sees:
			chase_time_left = 5.0
			_steer_to(mushroom.position, base_speed * 1.78, delta)
		else:
			chase_time_left -= delta
			if chase_time_left <= 0.0:
				_start_search()
			elif position.distance_to(last_seen_pos) > 12.0:
				_steer_to(last_seen_pos, base_speed * 1.78, delta)
			else:
				moving = false
				facing = facing.rotated(delta * 2.1)
	elif state == "SUSPICIOUS":
		if sees:
			moving = false
		else:
			moving = false
			if suspicion <= 0.03:
				state = "PATROL"
				patrol_index = _nearest_patrol_index()
			else:
				facing = facing.rotated(delta * 0.8)
	elif state == "INVESTIGATE":
		_update_investigate(delta)
	elif state == "SEARCH":
		_update_search(delta)
	elif state == "COLLECT":
		_update_collect(delta)
	elif state == "TEA":
		_update_tea(delta)
	else:  # PATROL
		state = "PATROL"
		if tea_breaks_left > 0:
			tea_cooldown -= delta
			if tea_cooldown <= 0.0:
				tea_breaks_left -= 1
				tea_time_left = TEA_DURATION
				tea_cooldown = randf_range(22.0, 38.0)
				state = "TEA"
				moving = false
				look_pause = 0.0
				wild_target = null
				if _cup_icon != null:
					# Alternate between a cup of tea and a shot glass from break to break.
					_cup_icon.texture = load("res://assets/sprites/shot_glass.svg") if drink_alcohol_next else load("res://assets/sprites/tea_cup.svg")
				drink_alcohol_next = not drink_alcohol_next
		if state == "PATROL":
			if look_pause <= 0.0:
				var found = _find_visible_wild_mushroom()
				if found != null:
					wild_target = found
					collect_time_left = WILD_COLLECT_TIMEOUT
					state = "COLLECT"
					moving = false
			if state == "PATROL":
				_walk_patrol(delta)

	# Catching: quick on the open ground, but pulling the mushroom out of a bush
	# takes noticeably longer (and resets if the hero gets out of reach).
	if game.state == game.State.PLAYING:
		if position.distance_to(mushroom.position) <= CATCH_RADIUS:
			var grab_time: float = GRAB_TIME_BUSH if mushroom.in_bush else GRAB_TIME_OUTSIDE
			grab_progress = minf(1.0, grab_progress + delta / grab_time)
			if grab_progress >= 1.0:
				game.lose("%s %s тебя и %s в корзинку." % [picker_name, seen_verb, pick_verb])
		else:
			grab_progress = maxf(0.0, grab_progress - delta * 2.0)
	else:
		grab_progress = 0.0

	_was_seen = sees
	_update_visuals(delta)


func stun(duration: float) -> void:
	state = "STUNNED"
	stun_time_left = duration
	moving = false
	suspicion = 0.0
	grab_progress = 0.0
	wild_target = null
	collect_time_left = 0.0
	tea_time_left = 0.0
	search_points.clear()
	search_wait = 0.0
	look_pause = 0.0
	if _badge != null:
		_badge.text = ""
	if _bar_bg != null:
		_bar_bg.visible = false
	if _bar_fill != null:
		_bar_fill.visible = false


func _start_chase() -> void:
	if state == "CHASE":
		return
	state = "CHASE"
	suspicion = 1.0
	chase_time_left = 5.0
	moving = false
	wild_target = null
	collect_time_left = 0.0
	tea_time_left = 0.0
	search_points.clear()
	if game != null:
		game.on_gatherer_chase_started(self)


func _start_search() -> void:
	state = "SEARCH"
	suspicion = 0.35
	moving = false
	wild_target = null
	collect_time_left = 0.0
	tea_time_left = 0.0
	search_points.clear()
	search_index = 0
	search_wait = 0.0
	search_time_left = 7.0
	var candidates: Array = []
	for b in forest.get_bushes():
		var c: Vector2 = b["pos"]
		var d := c.distance_to(last_seen_pos)
		if d <= 330.0:
			candidates.append({"pos": c, "d": d})
	candidates.sort_custom(func(a, b): return float(a["d"]) < float(b["d"]))
	for i in range(mini(2, candidates.size())):
		var point: Vector2 = candidates[i]["pos"]
		search_points.append(point)
	if search_points.is_empty():
		state = "PATROL"
		suspicion = 0.0
		patrol_index = _nearest_patrol_index()
		return
	if game != null:
		game.on_gatherer_search(self)


func _update_search(delta: float) -> void:
	search_time_left -= delta
	if search_time_left <= 0.0 or search_index >= search_points.size():
		state = "PATROL"
		suspicion = 0.0
		moving = false
		patrol_index = _nearest_patrol_index()
		return
	if search_wait > 0.0:
		search_wait -= delta
		moving = false
		facing = facing.rotated(delta * 1.7)
		if search_wait <= 0.0:
			search_index += 1
		return
	var target: Vector2 = search_points[search_index]
	if position.distance_to(target) > 14.0:
		_steer_to(target, base_speed * 1.1, delta)
	else:
		search_wait = 1.1
		moving = false


func _update_investigate(delta: float) -> void:
	investigate_time_left -= delta
	if investigate_time_left <= 0.0:
		state = "PATROL"
		suspicion = 0.0
		moving = false
		patrol_index = _nearest_patrol_index()
		return
	if position.distance_to(investigate_pos) > 14.0:
		_steer_to(investigate_pos, base_speed * 1.18, delta)
	else:
		moving = false
		facing = facing.rotated(delta * 2.0)


func _update_collect(delta: float) -> void:
	if wild_target == null or not is_instance_valid(wild_target) or wild_target.collected:
		wild_target = null
		collect_time_left = 0.0
		state = "PATROL"
		moving = false
		return
	collect_time_left -= delta
	if collect_time_left <= 0.0:
		wild_target = null
		collect_time_left = 0.0
		state = "PATROL"
		moving = false
		return
	var target_pos: Vector2 = wild_target.position
	var to: Vector2 = target_pos - position
	if to.length() <= WILD_PICK_RADIUS:
		var target = wild_target
		wild_target = null
		collect_time_left = 0.0
		if game != null:
			game.collect_wild_mushroom(target, self)
		state = "PATROL"
		moving = false
		look_pause = 0.35
		look_phase = 0.0
		look_base_facing = facing
		return
	_steer_to(target_pos, base_speed * WILD_RUN_MULT, delta)


func _update_tea(delta: float) -> void:
	tea_time_left -= delta
	moving = false
	if tea_time_left <= 0.0:
		tea_time_left = 0.0
		state = "PATROL"
		look_pause = 0.3
		look_phase = 0.0
		look_base_facing = facing


func _find_visible_wild_mushroom():
	if game == null or forest == null:
		return null
	var best = null
	var best_dist := INF
	for m in game.wild_mushrooms:
		if m == null or not is_instance_valid(m) or m.collected:
			continue
		var target_pos: Vector2 = m.position
		var to: Vector2 = target_pos - position
		var d := to.length()
		if d > WILD_VISION_RANGE:
			continue
		if d > 18.0 and absf(facing.angle_to(to)) > WILD_VISION_HALF_ANGLE:
			continue
		if forest.segment_blocked(position, target_pos):
			continue
		if d < best_dist:
			best_dist = d
			best = m
	return best


## Called by the game for a nearby rustle or a teammate's shout.
func hear_noise(pos: Vector2) -> bool:
	if state == "CHASE" or state == "STUNNED":
		return false
	var was := state
	state = "INVESTIGATE"
	investigate_pos = pos
	investigate_time_left = 4.5
	suspicion = maxf(suspicion, 0.3)
	wild_target = null
	collect_time_left = 0.0
	tea_time_left = 0.0
	search_points.clear()
	search_wait = 0.0
	look_pause = 0.0
	return was != "INVESTIGATE"


func hear_call(pos: Vector2) -> bool:
	if state == "CHASE" or state == "STUNNED":
		return false
	var was := state
	state = "INVESTIGATE"
	investigate_pos = pos
	investigate_time_left = 5.5
	suspicion = maxf(suspicion, 0.42)
	wild_target = null
	collect_time_left = 0.0
	tea_time_left = 0.0
	search_points.clear()
	search_wait = 0.0
	look_pause = 0.0
	return was != "INVESTIGATE"


func _nearest_patrol_index() -> int:
	var best := 0
	var best_dist := INF
	for i in range(patrol_points.size()):
		var d := position.distance_to(patrol_points[i])
		if d < best_dist:
			best_dist = d
			best = i
	return best


func _walk_patrol(delta: float) -> void:
	if patrol_points.is_empty():
		moving = false
		return
	if look_pause > 0.0:
		look_pause -= delta
		look_phase += delta
		moving = false
		facing = look_base_facing.rotated(sin(look_phase * 4.2) * 0.6 * look_dir).normalized()
		return
	var target: Vector2 = patrol_points[patrol_index]
	if position.distance_to(target) < 9.0:
		patrol_index = (patrol_index + 1) % patrol_points.size()
		look_pause = randf_range(0.6, 1.3)
		look_phase = 0.0
		look_base_facing = facing
		look_dir = 1.0 if randf() > 0.5 else -1.0
		moving = false
		return
	_steer_to(target, base_speed, delta)


func _steer_to(target: Vector2, speed: float, delta: float) -> void:
	var to := target - position
	if to.length() < 6.0:
		moving = false
		return
	var dir := to.normalized()
	var steer := dir

	# Simple look-ahead steering around tree trunks.
	for t in forest.get_trees():
		var c: Vector2 = t["pos"]
		var avoid_r: float = float(t["r"]) * 0.66 + 26.0
		var off := position - c
		var d := off.length()
		if d < avoid_r + 42.0:
			var ahead := position + dir * 44.0
			if ahead.distance_to(c) < avoid_r:
				var tangent: Vector2
				if d > 0.001:
					tangent = off.normalized().orthogonal()
				else:
					tangent = dir.orthogonal()
				if tangent.dot(dir) < 0.0:
					tangent = -tangent
				steer = (tangent * 1.4 + dir * 0.55).normalized()
				break

	var next := position + steer * speed * delta
	next = forest.resolve_collision(next, BODY_RADIUS)
	next.x = clampf(next.x, BOUNDS.position.x + 10.0, BOUNDS.end.x - 10.0)
	next.y = clampf(next.y, BOUNDS.position.y + 8.0, BOUNDS.end.y - 8.0)
	var moved := next - position
	if moved.length() > 0.05:
		position = next
		facing = facing.slerp(moved.normalized(), clampf(delta * 8.0, 0.0, 1.0)).normalized()
		walk_time += delta * (speed / 78.0)
		moving = true
	else:
		moving = false


func _can_see() -> bool:
	if mushroom == null:
		return false
	var to: Vector2 = mushroom.position - position
	var dist := to.length()
	if mushroom.in_bush:
		if dist > HIDDEN_DETECT_RADIUS:
			return false
		return not forest.segment_blocked(position, mushroom.position)
	if dist > VISION_RANGE:
		return false
	if dist > 18.0 and absf(facing.angle_to(to)) > VISION_HALF_ANGLE:
		return false
	return not forest.segment_blocked(position, mushroom.position)


func _is_under_tree() -> bool:
	if forest == null:
		return false
	for t in forest.get_trees():
		var c: Vector2 = t["pos"]
		var r: float = float(t["r"]) * 0.95
		if position.distance_to(c) <= r:
			return true
	return false


func _update_visuals(delta: float) -> void:
	_anim_time += delta
	if _cup_icon != null:
		_cup_icon.visible = state == "TEA"
		if _cup_icon.visible:
			var cup_y := -138.0
			# Keep the tea icon below the top HUD bar even when the picker is near the top edge.
			if position.y + cup_y < 112.0:
				cup_y = 112.0 - position.y
			_cup_icon.position = Vector2(0.0, cup_y + sin(_anim_time * 3.2) * 2.2)
			_cup_icon.rotation = sin(_anim_time * 2.0) * 0.06
	if _stun_icon != null:
		_stun_icon.visible = state == "STUNNED"
		if _stun_icon.visible:
			var stars_y := -142.0
			if position.y + stars_y < 112.0:
				stars_y = 112.0 - position.y
			_stun_icon.position = Vector2(0.0, stars_y + sin(_anim_time * 4.0) * 2.4)
			_stun_icon.rotation = sin(_anim_time * 3.2) * 0.16
	if _sprite != null:
		if absf(facing.x) > 0.12:
			_sprite.flip_h = facing.x < 0.0
		var bob := -absf(sin(walk_time * 2.0)) * 2.6 if moving else 0.0
		_sprite.position = Vector2(0.0, SPRITE_BASE_Y + bob)
		var target_rot := sin(walk_time * 2.0) * 0.035 if moving else 0.0
		if state == "STUNNED":
			target_rot = sin(_anim_time * 5.0) * 0.07
		_sprite.rotation = move_toward(_sprite.rotation, target_rot, delta * 5.0)
		# Fade the picker slightly while walking beneath a tree canopy.
		var target_alpha := 0.58 if _is_under_tree() else 1.0
		var sprite_mod := _sprite.modulate
		sprite_mod.a = move_toward(sprite_mod.a, target_alpha, delta * 5.0)
		_sprite.modulate = sprite_mod

	if _badge != null:
		var badge_text := ""
		var badge_col := Color("ffd166")
		if state == "CHASE":
			badge_text = "!"
			badge_col = Color("ff5a4a")
		elif state == "COLLECT":
			badge_text = "!"
			badge_col = Color("ffe08a")
		elif state == "SUSPICIOUS" or state == "INVESTIGATE" or state == "SEARCH":
			badge_text = "?"
			badge_col = Color("ffd166")
		_badge.text = badge_text
		_badge.add_theme_color_override("font_color", badge_col)

	if _bar_bg != null and _bar_fill != null:
		var show_bar := suspicion > 0.04 and state != "CHASE" and state != "TEA" and state != "STUNNED"
		_bar_bg.visible = show_bar
		_bar_fill.visible = show_bar
		if show_bar:
			_bar_fill.size.x = 40.0 * clampf(suspicion, 0.0, 1.0)
			_bar_fill.color = Color("ffd166").lerp(Color("ff5a45"), clampf(suspicion, 0.0, 1.0))


func _draw() -> void:
	if game == null or game.state != game.State.PLAYING:
		return
	if state == "STUNNED":
		return
	_draw_vision_cone()


func _draw_vision_cone() -> void:
	var angle := facing.angle()
	var segments := 16
	var pts := PackedVector2Array()
	pts.append(Vector2.ZERO)
	for i in range(segments + 1):
		var a := angle - VISION_HALF_ANGLE + (2.0 * VISION_HALF_ANGLE) * float(i) / float(segments)
		pts.append(Vector2(cos(a), sin(a)) * VISION_RANGE)

	var fill: Color
	if state == "CHASE":
		fill = Color(1.0, 0.26, 0.20, 0.22)
	elif state == "SUSPICIOUS":
		fill = Color(1.0, 0.55, 0.20, 0.18 + suspicion * 0.08)
	elif state == "INVESTIGATE" or state == "SEARCH":
		fill = Color(1.0, 0.78, 0.38, 0.15)
	elif state == "COLLECT":
		fill = Color(0.72, 0.95, 0.58, 0.11)
	elif state == "TEA":
		fill = Color(1.0, 0.85, 0.55, 0.085)
	else:
		fill = Color(1.0, 0.92, 0.55, 0.115)
	draw_colored_polygon(pts, fill)

	var edge := Color(fill.r, fill.g, fill.b, 0.40)
	draw_line(Vector2.ZERO, pts[1], edge, 1.5, true)
	draw_line(Vector2.ZERO, pts[pts.size() - 1], edge, 1.5, true)
	draw_arc(Vector2.ZERO, VISION_RANGE, angle - VISION_HALF_ANGLE, angle + VISION_HALF_ANGLE, segments, edge, 1.6, true)
