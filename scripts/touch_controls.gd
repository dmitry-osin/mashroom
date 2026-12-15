extends Control
## On-screen touch controls for Android (and any touchscreen device):
## virtual joystick on the left, hold-to-rescue and spore-smoke ability buttons
## on the right, plus a small pause button. Handles real multi-touch via
## InputEventScreenTouch/ScreenDrag and also supports mouse events for desktop
## testing (emulated mouse events from touch are ignored for a short moment).

const JOY_CENTER := Vector2(140.0, 590.0)
const JOY_RADIUS := 64.0
const JOY_HIT_RADIUS := 92.0
const RESCUE_CENTER := Vector2(985.0, 598.0)
const RESCUE_RADIUS := 50.0
const ABILITY_CENTER := Vector2(1155.0, 605.0)
const ABILITY_RADIUS := 46.0
const PAUSE_CENTER := Vector2(1228.0, 128.0)
const PAUSE_RADIUS := 24.0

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


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = ThemeDB.fallback_font
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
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
		game.mushroom.touch_move = _joy_vector


func _set_rescue(held: bool) -> void:
	if game != null:
		game.touch_rescue_held = held


func _update_joy(pos: Vector2) -> void:
	var v := (pos - JOY_CENTER) / JOY_RADIUS
	if v.length() > 1.0:
		v = v.normalized()
	if v.length() < 0.12:
		v = Vector2.ZERO
	_joy_vector = v
	_apply_move()


func _input(event: InputEvent) -> void:
	if not active or game == null or game.state != game.State.PLAYING:
		return

	if event is InputEventScreenTouch:
		_emulate_guard = 0.3
		var pos: Vector2 = event.position
		if event.pressed:
			if _joy_touch == -1 and pos.distance_to(JOY_CENTER) <= JOY_HIT_RADIUS:
				_joy_touch = event.index
				_update_joy(pos)
			elif _rescue_touch == -1 and pos.distance_to(RESCUE_CENTER) <= RESCUE_RADIUS + 10.0:
				_rescue_touch = event.index
				_set_rescue(true)
			elif pos.distance_to(ABILITY_CENTER) <= ABILITY_RADIUS + 10.0:
				if game.spore_cooldown <= 0.001:
					_ability_flash = 0.22
					game.use_spore_ability()
			elif pos.distance_to(PAUSE_CENTER) <= PAUSE_RADIUS + 10.0:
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
			if not _mouse_joy and pos_free(mpos, JOY_CENTER, JOY_HIT_RADIUS):
				_mouse_joy = true
				_update_joy(mpos)
			elif not _mouse_rescue and pos_free(mpos, RESCUE_CENTER, RESCUE_RADIUS + 10.0):
				_mouse_rescue = true
				_set_rescue(true)
			elif pos_free(mpos, ABILITY_CENTER, ABILITY_RADIUS + 10.0):
				if game.spore_cooldown <= 0.001:
					_ability_flash = 0.22
					game.use_spore_ability()
			elif pos_free(mpos, PAUSE_CENTER, PAUSE_RADIUS + 10.0):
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


func pos_free(pos: Vector2, center: Vector2, radius: float) -> bool:
	return pos.distance_to(center) <= radius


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
	var is_active := _joy_touch != -1 or _mouse_joy
	draw_circle(JOY_CENTER, JOY_RADIUS, Color(0.05, 0.09, 0.07, 0.42))
	draw_arc(JOY_CENTER, JOY_RADIUS, 0.0, TAU, 40, Color(1.0, 0.92, 0.75, 0.36), 3.0, true)
	# small direction chevrons
	var chev_col := Color(1.0, 0.92, 0.75, 0.32)
	for i in range(4):
		var ang := float(i) * PI * 0.5
		var dir := Vector2(cos(ang), sin(ang))
		var tip := JOY_CENTER + dir * (JOY_RADIUS - 12.0)
		var perp := dir.orthogonal() * 6.0
		var base := tip - dir * 9.0
		draw_colored_polygon(PackedVector2Array([tip, base + perp, base - perp]), chev_col)

	var knob: Vector2 = JOY_CENTER + _joy_vector * JOY_RADIUS
	var knob_col := Color(0.96, 0.91, 0.76, 0.68) if is_active else Color(0.86, 0.82, 0.70, 0.42)
	draw_circle(knob, 27.0, knob_col)
	draw_arc(knob, 27.0, 0.0, TAU, 28, Color(1.0, 1.0, 1.0, 0.5), 2.0, true)
	_draw_text("ХОДЬБА", Vector2(JOY_CENTER.x, JOY_CENTER.y - JOY_RADIUS - 16.0), 11, Color(0.92, 0.94, 0.84, 0.55))


func _draw_rescue_button() -> void:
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
	draw_circle(RESCUE_CENTER, RESCUE_RADIUS, fill)
	draw_arc(RESCUE_CENTER, RESCUE_RADIUS, 0.0, TAU, 36, Color(border.r, border.g, border.b, 0.78), 3.0, true)

	if nb != null and cd > 0.001:
		var frac: float = clampf(1.0 - cd / maxf(game.rescue_cooldown_max, 0.01), 0.0, 1.0)
		draw_arc(RESCUE_CENTER, RESCUE_RADIUS + 6.0, -PI * 0.5, -PI * 0.5 + TAU * frac, 36, Color("9bd6ff"), 5.0, true)
		_draw_text("СПАСТИ", RESCUE_CENTER, 14, text_col, -9.0)
		_draw_text("%d с" % int(ceil(cd)), RESCUE_CENTER, 16, text_col, 11.0)
	elif nb != null:
		var prog: float = clampf(nb.rescue_progress, 0.0, 1.0)
		draw_arc(RESCUE_CENTER, RESCUE_RADIUS + 6.0, -PI * 0.5, -PI * 0.5 + TAU * prog, 36, Color("ffe08a").lerp(Color("8fe08a"), prog), 5.0, true)
		if _rescue_touch != -1 or _mouse_rescue:
			draw_circle(RESCUE_CENTER, RESCUE_RADIUS - 6.0, Color(0.55, 0.95, 0.55, 0.16))
		_draw_text("СПАСТИ", RESCUE_CENTER, 17, text_col, 1.0)
	else:
		_draw_text("СПАСТИ", RESCUE_CENTER, 17, text_col, 1.0)


func _draw_ability_button() -> void:
	var cd: float = game.spore_cooldown
	var ready: bool = cd <= 0.001
	var border := Color("9be08a") if ready else Color("9bd6ff")
	var fill := Color(0.08, 0.16, 0.11, 0.78) if ready else Color(0.05, 0.09, 0.07, 0.72)
	draw_circle(ABILITY_CENTER, ABILITY_RADIUS, fill)
	draw_arc(ABILITY_CENTER, ABILITY_RADIUS, 0.0, TAU, 36, Color(border.r, border.g, border.b, 0.78), 3.0, true)
	if _ability_flash > 0.0:
		var fa: float = _ability_flash / 0.22
		draw_arc(ABILITY_CENTER, ABILITY_RADIUS + 7.0, 0.0, TAU, 36, Color(1.0, 1.0, 0.9, 0.55 * fa), 4.0, true)
	if ready:
		_draw_text("ДЫМ", ABILITY_CENTER, 18, Color("dff7d0"), -5.0)
		_draw_text("споры", ABILITY_CENTER, 12, Color(0.87, 0.93, 0.84, 0.78), 14.0)
	else:
		var frac: float = clampf(1.0 - cd / maxf(game.spore_cooldown_max, 0.01), 0.0, 1.0)
		draw_arc(ABILITY_CENTER, ABILITY_RADIUS + 6.0, -PI * 0.5, -PI * 0.5 + TAU * frac, 36, Color("9bd6ff"), 5.0, true)
		_draw_text(str(int(ceil(cd))), ABILITY_CENTER, 24, Color("e4f4ff"), -2.0)
		_draw_text("сек", ABILITY_CENTER, 11, Color(0.82, 0.92, 0.98, 0.78), 18.0)


func _draw_pause_button() -> void:
	draw_circle(PAUSE_CENTER, PAUSE_RADIUS, Color(0.05, 0.09, 0.07, 0.62))
	draw_arc(PAUSE_CENTER, PAUSE_RADIUS, 0.0, TAU, 30, Color(1.0, 0.92, 0.75, 0.55), 2.4, true)
	draw_rect(Rect2(PAUSE_CENTER.x - 8.0, PAUSE_CENTER.y - 8.0, 5.5, 16.0), Color(0.96, 0.92, 0.8, 0.92))
	draw_rect(Rect2(PAUSE_CENTER.x + 2.5, PAUSE_CENTER.y - 8.0, 5.5, 16.0), Color(0.96, 0.92, 0.8, 0.92))
