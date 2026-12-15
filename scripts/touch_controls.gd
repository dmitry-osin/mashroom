extends Control
## On-screen touch controls for Android (and any touchscreen device):
## a large virtual joystick on the left, hold-to-rescue and spore-smoke ability
## buttons on the right, plus a pause button. Handles real multi-touch via
## InputEventScreenTouch/ScreenDrag and also supports mouse events for testing.

const JOY_RADIUS := 120.0
const JOY_HIT_RADIUS := 168.0
const JOY_LEFT_MARGIN := 56.0
const JOY_KNOB_RADIUS := 52.0
const JOY_TRAVEL := JOY_RADIUS - JOY_KNOB_RADIUS - 4.0
const RESCUE_RADIUS := 62.0
const ABILITY_RADIUS := 58.0
const PAUSE_RADIUS := 32.0
const SCREEN_MARGIN := 24.0
const BOTTOM_STRIP := 34.0
const BOTTOM_GAP := 24.0

var game
var active := false

var _font: Font
var _joy_touch := -1
var _rescue_touch := -1
var _mouse_joy := false
var _mouse_rescue := false
var _joy_vector := Vector2.ZERO
var _ability_flash := 0.0
var _emulate_guard := 0.0
var _use_mouse_fallback := true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = ThemeDB.fallback_font
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	# On real touch devices ignore mouse events entirely: Godot emulates mouse from
	# touch and mixing both can leave the joystick stuck after lifting a finger.
	_use_mouse_fallback = not (OS.has_feature("mobile") or DisplayServer.is_touchscreen_available())
	set_process(true)
	set_process_input(true)


func set_game(g) -> void:
	game = g


func set_active(value: bool) -> void:
	active = value
	visible = value
	if not active:
		release_inputs()
	queue_redraw()


func release_inputs() -> void:
	_joy_touch = -1
	_rescue_touch = -1
	_mouse_joy = false
	_mouse_rescue = false
	_joy_vector = Vector2.ZERO
	_apply_move()
	_set_rescue(false)


func _joy_center() -> Vector2:
	return Vector2(JOY_LEFT_MARGIN + JOY_RADIUS, size.y - BOTTOM_STRIP - BOTTOM_GAP - JOY_RADIUS)


func _ability_center() -> Vector2:
	return Vector2(size.x - SCREEN_MARGIN - ABILITY_RADIUS, size.y - BOTTOM_STRIP - BOTTOM_GAP - ABILITY_RADIUS)


func _rescue_center() -> Vector2:
	var ability := _ability_center()
	return Vector2(ability.x - ABILITY_RADIUS - SCREEN_MARGIN - RESCUE_RADIUS, size.y - BOTTOM_STRIP - BOTTOM_GAP - RESCUE_RADIUS)


func _pause_center() -> Vector2:
	return Vector2(size.x - 44.0, 128.0)


func _process(delta: float) -> void:
	_emulate_guard = maxf(0.0, _emulate_guard - delta)
	_ability_flash = maxf(0.0, _ability_flash - delta)
	if game == null:
		return
	var should_show: bool = active and game.state != game.State.MENU
	if visible != should_show:
		visible = should_show
	if active and game.state != game.State.PLAYING:
		release_inputs()
	if visible:
		queue_redraw()


func _apply_move() -> void:
	if game != null and game.mushroom != null:
		# Holding the rescue button anchors the mushroom so it stands still to free a friend.
		if game.touch_rescue_held:
			game.mushroom.touch_move = Vector2.ZERO
		else:
			game.mushroom.touch_move = _joy_vector


func _set_rescue(held: bool) -> void:
	if game != null:
		game.touch_rescue_held = held
	_apply_move()


func _update_joy(pos: Vector2) -> void:
	var v := (pos - _joy_center()) / JOY_TRAVEL
	if v.length() > 1.0:
		v = v.normalized()
	if v.length() < 0.12:
		v = Vector2.ZERO
	_joy_vector = v
	_apply_move()


func _input(event: InputEvent) -> void:
	if not active or game == null or game.state != game.State.PLAYING:
		return
	if not _use_mouse_fallback and (event is InputEventMouseButton or event is InputEventMouseMotion):
		return

	if event is InputEventScreenTouch:
		_emulate_guard = 0.3
		var pos: Vector2 = event.position
		if event.pressed:
			if _joy_touch == -1 and pos.distance_to(_joy_center()) <= JOY_HIT_RADIUS:
				_joy_touch = event.index
				_update_joy(pos)
			elif _rescue_touch == -1 and pos.distance_to(_rescue_center()) <= RESCUE_RADIUS + 12.0:
				_rescue_touch = event.index
				_set_rescue(true)
			elif pos.distance_to(_ability_center()) <= ABILITY_RADIUS + 12.0:
				if game.spore_cooldown <= 0.001:
					_ability_flash = 0.22
					game.use_spore_ability()
			elif pos.distance_to(_pause_center()) <= PAUSE_RADIUS + 12.0:
				game.toggle_pause()
		else:
			if event.index == _joy_touch:
				_joy_touch = -1
				_joy_vector = Vector2.ZERO
				_apply_move()
			if event.index == _rescue_touch:
				_rescue_touch = -1
				_set_rescue(false)
	elif event is InputEventScreenDrag:
		_emulate_guard = 0.3
		if event.index == _joy_touch:
			_update_joy(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if _emulate_guard > 0.0:
			return
		var mpos: Vector2 = event.position
		if event.pressed:
			if not _mouse_joy and mpos.distance_to(_joy_center()) <= JOY_HIT_RADIUS:
				_mouse_joy = true
				_update_joy(mpos)
			elif not _mouse_rescue and mpos.distance_to(_rescue_center()) <= RESCUE_RADIUS + 12.0:
				_mouse_rescue = true
				_set_rescue(true)
			elif mpos.distance_to(_ability_center()) <= ABILITY_RADIUS + 12.0:
				if game.spore_cooldown <= 0.001:
					_ability_flash = 0.22
					game.use_spore_ability()
			elif mpos.distance_to(_pause_center()) <= PAUSE_RADIUS + 12.0:
				game.toggle_pause()
		else:
			if _mouse_joy:
				_mouse_joy = false
				_joy_vector = Vector2.ZERO
				_apply_move()
			if _mouse_rescue:
				_mouse_rescue = false
				_set_rescue(false)
	elif event is InputEventMouseMotion:
		if _emulate_guard > 0.0:
			return
		if _mouse_joy:
			_update_joy(event.position)


func _draw() -> void:
	if game == null:
		return
	_draw_joystick()
	_draw_rescue_button()
	_draw_ability_button()
	_draw_pause_button()


func _draw_text(text: String, center: Vector2, font_size: int, color: Color, y_off: float = 0.0) -> void:
	var w := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(_font, Vector2(center.x - w * 0.5, center.y + y_off + font_size * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _draw_joystick() -> void:
	var center := _joy_center()
	var is_active := _joy_touch != -1 or _mouse_joy
	draw_circle(center, JOY_RADIUS, Color(0.05, 0.09, 0.07, 0.44))
	draw_arc(center, JOY_RADIUS, 0.0, TAU, 48, Color(1.0, 0.92, 0.75, 0.42), 5.0, true)
	var chev_col := Color(1.0, 0.92, 0.75, 0.35)
	for i in range(4):
		var ang := float(i) * PI * 0.5
		var dir := Vector2(cos(ang), sin(ang))
		var tip := center + dir * (JOY_RADIUS - 22.0)
		var perp := dir.orthogonal() * 12.0
		var base := tip - dir * 17.0
		draw_colored_polygon(PackedVector2Array([tip, base + perp, base - perp]), chev_col)

	var knob: Vector2 = center + _joy_vector * JOY_TRAVEL
	var knob_col := Color(0.96, 0.91, 0.76, 0.72) if is_active else Color(0.86, 0.82, 0.70, 0.48)
	draw_circle(knob, JOY_KNOB_RADIUS, knob_col)
	draw_arc(knob, JOY_KNOB_RADIUS, 0.0, TAU, 36, Color(1.0, 1.0, 1.0, 0.55), 3.5, true)
	draw_circle(knob, JOY_KNOB_RADIUS * 0.35, Color(1.0, 1.0, 1.0, 0.12))
	_draw_text("ХОДЬБА", Vector2(center.x, center.y - JOY_RADIUS - 20.0), 16, Color(0.92, 0.94, 0.84, 0.65))


func _draw_rescue_button() -> void:
	var center := _rescue_center()
	var nb = game.get_nearby_basket()
	var cd: float = game.rescue_cooldown
	var border := Color(0.78, 0.82, 0.74, 0.32)
	var fill := Color(0.05, 0.09, 0.07, 0.55)
	var text_col := Color(0.82, 0.86, 0.78, 0.45)
	if nb != null:
		if cd > 0.001:
			border = Color("9bd6ff")
			fill = Color(0.05, 0.09, 0.07, 0.72)
			text_col = Color("d9f0ff")
		else:
			border = Color("8fe08a")
			fill = Color(0.08, 0.16, 0.11, 0.82)
			text_col = Color("e9ffd9")
	draw_circle(center, RESCUE_RADIUS, fill)
	draw_arc(center, RESCUE_RADIUS, 0.0, TAU, 40, Color(border.r, border.g, border.b, 0.80), 4.0, true)

	if nb != null and cd > 0.001:
		var frac: float = clampf(1.0 - cd / maxf(game.rescue_cooldown_max, 0.01), 0.0, 1.0)
		draw_arc(center, RESCUE_RADIUS + 8.0, -PI * 0.5, -PI * 0.5 + TAU * frac, 40, Color("9bd6ff"), 6.0, true)
		_draw_text("СПАСТИ", center, 16, text_col, -12.0)
		_draw_text("%d с" % int(ceil(cd)), center, 20, text_col, 14.0)
	elif nb != null:
		var prog: float = clampf(nb.rescue_progress, 0.0, 1.0)
		draw_arc(center, RESCUE_RADIUS + 8.0, -PI * 0.5, -PI * 0.5 + TAU * prog, 40, Color("ffe08a").lerp(Color("8fe08a"), prog), 6.0, true)
		if _rescue_touch != -1 or _mouse_rescue:
			draw_circle(center, RESCUE_RADIUS - 8.0, Color(0.55, 0.95, 0.55, 0.16))
		_draw_text("СПАСТИ", center, 21, text_col, 2.0)
	else:
		_draw_text("СПАСТИ", center, 20, text_col, 2.0)


func _draw_ability_button() -> void:
	var center := _ability_center()
	var cd: float = game.spore_cooldown
	var ready: bool = cd <= 0.001
	var border := Color("9be08a") if ready else Color("9bd6ff")
	var fill := Color(0.08, 0.16, 0.11, 0.78) if ready else Color(0.05, 0.09, 0.07, 0.72)
	draw_circle(center, ABILITY_RADIUS, fill)
	draw_arc(center, ABILITY_RADIUS, 0.0, TAU, 40, Color(border.r, border.g, border.b, 0.80), 4.0, true)
	if _ability_flash > 0.0:
		var fa: float = _ability_flash / 0.22
		draw_arc(center, ABILITY_RADIUS + 9.0, 0.0, TAU, 40, Color(1.0, 1.0, 0.9, 0.55 * fa), 5.0, true)
	if ready:
		_draw_text("ДЫМ", center, 22, Color("dff7d0"), -7.0)
		_draw_text("споры", center, 14, Color(0.87, 0.93, 0.84, 0.80), 17.0)
	else:
		var frac: float = clampf(1.0 - cd / maxf(game.spore_cooldown_max, 0.01), 0.0, 1.0)
		draw_arc(center, ABILITY_RADIUS + 8.0, -PI * 0.5, -PI * 0.5 + TAU * frac, 40, Color("9bd6ff"), 6.0, true)
		_draw_text(str(int(ceil(cd))), center, 28, Color("e4f4ff"), -3.0)
		_draw_text("сек", center, 13, Color(0.82, 0.92, 0.98, 0.80), 21.0)


func _draw_pause_button() -> void:
	var center := _pause_center()
	draw_circle(center, PAUSE_RADIUS, Color(0.05, 0.09, 0.07, 0.62))
	draw_arc(center, PAUSE_RADIUS, 0.0, TAU, 32, Color(1.0, 0.92, 0.75, 0.55), 3.0, true)
	draw_rect(Rect2(center.x - 11.0, center.y - 11.0, 7.0, 22.0), Color(0.96, 0.92, 0.8, 0.92))
	draw_rect(Rect2(center.x + 4.0, center.y - 11.0, 7.0, 22.0), Color(0.96, 0.92, 0.8, 0.92))
