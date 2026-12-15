extends Control
## Title screen, pause menu and win/lose overlays built from real Control nodes
## (focusable, mouse-clickable buttons) over a vector backdrop illustration.

const BG_PATH := "res://assets/ui/menu_bg.svg"
const BG_WIDE_PATH := "res://assets/ui/menu_bg_wide.svg"

const SETTING_ROWS := [
	{"prop": "spore_cooldown_max", "label": "Время отката дыма из спор", "min": 5.0, "max": 60.0, "step": 5.0, "fmt": "seconds"},
	{"prop": "rescue_cooldown_max", "label": "Ожидание до следующего спасения", "min": 1.0, "max": 20.0, "step": 1.0, "fmt": "seconds"},
	{"prop": "spore_stun_duration", "label": "Время оглушения от спор", "min": 1.0, "max": 15.0, "step": 1.0, "fmt": "seconds"},
	{"prop": "round_seconds", "label": "Время раунда", "min": 30.0, "max": 600.0, "step": 15.0, "fmt": "time"},
	{"prop": "total_mushrooms", "label": "Количество грибов", "min": 1.0, "max": 24.0, "step": 1.0, "fmt": "int"},
	{"prop": "min_rescue_percent", "label": "Минимальный процент спасения", "min": 5.0, "max": 100.0, "step": 5.0, "fmt": "percent"},
]

var game

var _bg: TextureRect
var _bg_normal_tex: Texture2D
var _bg_wide_tex: Texture2D
var _shade: ColorRect
var _content: Control
var _current_mode := "none"
var _current_data: Dictionary = {}
var _sound_buttons: Array[Button] = []
var _settings_value_labels: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_bg = TextureRect.new()
	_bg.name = "Background"
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists(BG_PATH):
		_bg_normal_tex = load(BG_PATH)
	if ResourceLoader.exists(BG_WIDE_PATH):
		_bg_wide_tex = load(BG_WIDE_PATH)
	_bg.texture = _bg_normal_tex
	add_child(_bg)
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_viewport().size_changed.connect(_update_bg_texture)

	_shade = ColorRect.new()
	_shade.name = "Shade"
	_shade.color = Color(0.02, 0.05, 0.04, 0.25)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_content = Control.new()
	_content.name = "Content"
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	hide_all()


func set_game(g) -> void:
	game = g


func hide_all() -> void:
	_current_mode = "none"
	visible = false
	_bg.visible = false
	_shade.visible = false
	_clear_content()


func show_mode(mode: String, data: Dictionary = {}) -> void:
	_current_mode = mode
	_current_data = data.duplicate()
	visible = true
	_rebuild()


func refresh_sound() -> void:
	for b in _sound_buttons:
		if is_instance_valid(b):
			b.text = _sound_text()


func _clear_content() -> void:
	_sound_buttons.clear()
	_settings_value_labels.clear()
	for c in _content.get_children():
		_content.remove_child(c)
		c.queue_free()


func _update_bg_texture() -> void:
	if _bg == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var is_wide: bool = vp.x / maxf(vp.y, 1.0) >= 1.95
	if is_wide and _bg_wide_tex != null:
		_bg.texture = _bg_wide_tex
	else:
		_bg.texture = _bg_normal_tex


func _rebuild() -> void:
	_clear_content()
	_update_bg_texture()
	_bg.visible = _current_mode == "menu" or _current_mode == "settings"
	_shade.visible = true
	match _current_mode:
		"menu":
			_shade.color = Color(0.03, 0.06, 0.05, 0.20)
			_build_menu()
		"settings":
			_shade.color = Color(0.03, 0.06, 0.05, 0.38)
			_build_settings()
		"pause":
			_shade.color = Color(0.02, 0.05, 0.04, 0.66)
			_build_pause()
		"won", "lost":
			_shade.color = Color(0.02, 0.05, 0.04, 0.68)
			_build_end()


func _sound_text() -> String:
	var on: bool = game == null or game.audio == null or game.audio.enabled
	return "ЗВУК: ВКЛЮЧЁН" if on else "ЗВУК: ВЫКЛЮЧЕН"


func _build_menu() -> void:
	var box := VBoxContainer.new()
	box.position = Vector2(86.0, 42.0)
	box.custom_minimum_size = Vector2(600.0, 0.0)
	box.add_theme_constant_override("separation", 7)
	_content.add_child(box)

	var kicker := _make_label("МАЛЕНЬКИЙ МУХОМОР • БОЛЬШАЯ ОСТОРОЖНОСТЬ", 15, Color("f0c981"))
	box.add_child(kicker)

	var title := _make_label("MashRoom", 82, Color("ffe9bd"))
	title.add_theme_constant_override("outline_size", 14)
	title.add_theme_color_override("font_outline_color", Color(0.03, 0.10, 0.07, 0.92))
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.55))
	title.add_theme_constant_override("shadow_offset_x", 4)
	title.add_theme_constant_override("shadow_offset_y", 6)
	box.add_child(title)

	var title_sub := _make_label("Грибной хоррор", 34, Color("f0c981"))
	title_sub.add_theme_constant_override("outline_size", 8)
	title_sub.add_theme_color_override("font_outline_color", Color(0.05, 0.13, 0.09, 0.9))
	box.add_child(title_sub)

	var subtitle := _make_label("Ты — маленький мухомор. Спаси все грибки из корзин и не попадись грибникам до заката.", 19, Color("f4ecd8"))
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.custom_minimum_size = Vector2(540.0, 0.0)
	box.add_child(subtitle)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0.0, 10.0)
	box.add_child(gap)

	var play_btn := _make_button("ИГРАТЬ", true, func(): game.start_game(), 340.0, 25)
	box.add_child(play_btn)
	play_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

	var sound_btn := _make_button(_sound_text(), false, func(): game.toggle_sound(), 340.0, 19)
	box.add_child(sound_btn)
	sound_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_sound_buttons.append(sound_btn)

	var settings_btn := _make_button("НАСТРОЙКИ", false, func(): show_mode("settings"), 340.0, 19)
	box.add_child(settings_btn)
	settings_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

	var gap2 := Control.new()
	gap2.custom_minimum_size = Vector2(0.0, 4.0)
	box.add_child(gap2)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.11, 0.08, 0.82), Color(0.95, 0.78, 0.42, 0.32), 12))
	card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_child(card)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 13)
	margin.add_theme_constant_override("margin_bottom", 13)
	card.add_child(margin)

	var rc := int(round(game.rescue_cooldown_max))
	var stun_secs := int(round(game.spore_stun_duration))
	var spore_secs := int(round(game.spore_cooldown_max))
	var controls_text: String
	if game.touch_ui_active:
		controls_text = "Джойстик слева — движение\nКнопка «СПАСТИ» — удерживай у корзины; передышка %d сек\nКнопка «ДЫМ» — оглушает грибника на %d сек (откат %d сек)\nГрибники собирают дикие грибы в свои корзины — не попадись и ты!\nПауза — кнопка сверху справа • Звук — кнопка выше" % [rc, stun_secs, spore_secs]
	else:
		controls_text = "WASD / стрелки — двигаться\nE (держать) — спасти грибок; передышка %d сек\nПРОБЕЛ / Q — дым из спор: оглушает грибника на %d сек (откат %d сек)\nГрибники собирают дикие грибы в свои корзины — не попадись и ты!\nКусты прячут, но шорох слышат • P / Esc — пауза • M — звук" % [rc, stun_secs, spore_secs]
	var controls := _make_label(controls_text, 15, Color(0.88, 0.92, 0.82, 0.92))
	controls.add_theme_constant_override("line_spacing", 4)
	margin.add_child(controls)

	play_btn.call_deferred("grab_focus")


func _build_settings() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760.0, 0.0)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.07, 0.11, 0.09, 0.97), Color(0.95, 0.78, 0.42, 0.78), 18, 3))
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 42)
	margin.add_theme_constant_override("margin_right", 42)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 26)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	margin.add_child(box)

	var title := _make_label("НАСТРОЙКИ", 42, Color("ffe9bd"), HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(title)
	var hint := _make_label("Изменения применяются к следующему раунду и сохраняются", 14, Color(0.85, 0.90, 0.78, 0.7), HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(hint)
	box.add_child(_make_spacer(4.0))

	for row in SETTING_ROWS:
		box.add_child(_build_setting_row(row))

	box.add_child(_make_spacer(4.0))
	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	box.add_child(btn_row)

	var reset_btn := _make_button("СБРОСИТЬ ПО УМОЛЧАНИЮ", false, func(): _on_reset_settings_pressed(), 310.0, 17)
	btn_row.add_child(reset_btn)
	var back_btn := _make_button("НАЗАД", true, func(): game.go_to_menu(), 190.0, 21)
	btn_row.add_child(back_btn)
	back_btn.call_deferred("grab_focus")


func _build_setting_row(row: Dictionary) -> HBoxContainer:
	var prop := str(row["prop"])
	var min_v := float(row["min"])
	var max_v := float(row["max"])
	var step := float(row["step"])
	var fmt := str(row["fmt"])

	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	line.alignment = BoxContainer.ALIGNMENT_CENTER

	var label := _make_label(str(row["label"]), 18, Color("f4ecd8"))
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_child(label)

	var minus_btn := _make_button("-", false, func(): _adjust_setting(prop, min_v, max_v, step, -1.0), 54.0, 21)
	minus_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(minus_btn)

	var value_label := _make_label("", 18, Color("ffe9bd"), HORIZONTAL_ALIGNMENT_CENTER)
	value_label.custom_minimum_size = Vector2(88.0, 0.0)
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_child(value_label)
	_settings_value_labels[prop] = value_label

	var plus_btn := _make_button("+", false, func(): _adjust_setting(prop, min_v, max_v, step, 1.0), 54.0, 21)
	plus_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(plus_btn)

	value_label.text = _format_setting_value(game.get_gameplay_setting(prop), fmt)
	return line


func _format_setting_value(value: float, fmt: String) -> String:
	match fmt:
		"time":
			var secs := int(round(value))
			return "%d:%02d" % [secs / 60, secs % 60]
		"percent":
			return "%d%%" % int(round(value))
		"seconds":
			return "%d с" % int(round(value))
		_:
			return "%d" % int(round(value))


func _adjust_setting(prop: String, min_v: float, max_v: float, step: float, delta: float) -> void:
	var current: float = game.get_gameplay_setting(prop)
	var next_value: float = clampf(current + step * delta, min_v, max_v)
	if prop == "total_mushrooms" or prop == "min_rescue_percent":
		next_value = roundf(next_value)
	game.set_gameplay_setting(prop, next_value)
	_refresh_setting_values()


func _refresh_setting_values() -> void:
	for row in SETTING_ROWS:
		var prop := str(row["prop"])
		if _settings_value_labels.has(prop):
			var lbl: Label = _settings_value_labels[prop]
			if is_instance_valid(lbl):
				lbl.text = _format_setting_value(game.get_gameplay_setting(prop), str(row["fmt"]))


func _on_reset_settings_pressed() -> void:
	game.reset_gameplay_settings()
	_refresh_setting_values()


func _build_pause() -> void:
	var box := _build_center_card(Color(0.95, 0.78, 0.42, 0.7), 520.0)
	var title := _make_label("ПАУЗА", 46, Color("ffe9bd"), HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(title)
	var left := int(ceil(maxf(game.time_left, 0.0))) if game != null else 0
	var subtitle := _make_label("До заката осталось: %d сек" % left, 19, Color(0.90, 0.93, 0.84, 0.9), HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(subtitle)
	box.add_child(_make_spacer(8.0))

	var resume_btn := _add_centered_button(box, "ПРОДОЛЖИТЬ", true, func(): game.resume_game())
	_add_centered_button(box, "НАЧАТЬ ЗАНОВО", false, func(): game.restart_game())
	var sound_btn := _add_centered_button(box, _sound_text(), false, func(): game.toggle_sound())
	_sound_buttons.append(sound_btn)
	_add_centered_button(box, "В МЕНЮ", false, func(): game.go_to_menu())
	resume_btn.call_deferred("grab_focus")


func _build_end() -> void:
	var won: bool = _current_mode == "won"
	var timeout: bool = bool(_current_data.get("timeout", false))
	var title_text := "ЗАКАТ! ТЫ СПАСЁН"
	var title_col := Color("b8f08f")
	if won:
		if bool(_current_data.get("all_rescued", true)):
			title_text = "ВСЕ ГРИБКИ СПАСЕНЫ!"
		else:
			title_text = "ЦЕЛЬ ДОСТИГНУТА!"
		title_col = Color("b8f08f")
	elif timeout:
		title_text = "ЗАКАТ НАСТУПИЛ"
		title_col = Color("ffb347")
	else:
		title_text = "ТЕБЯ СОРВАЛИ!"
		title_col = Color("ff6b5e")
	var border := Color(0.95, 0.78, 0.42, 0.82) if (won or timeout) else Color(1.0, 0.36, 0.30, 0.85)
	var box := _build_center_card(border, 600.0)

	var title := _make_label(
		title_text,
		38 if won else 42,
		title_col,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	box.add_child(title)

	var subtitle_text: String
	if won:
		if bool(_current_data.get("all_rescued", true)):
			subtitle_text = "Ты вытащил все грибки из корзин и успел уйти от грибников до заката."
		else:
			subtitle_text = "Ты спас %d из %d грибков — минимальная цель раунда выполнена." % [
				int(_current_data.get("rescued", 0)),
				int(_current_data.get("total", 0)),
			]
	else:
		subtitle_text = str(_current_data.get("reason", "Грибник сорвал тебя в корзинку."))
	var subtitle := _make_label(subtitle_text, 20, Color("f5ecd8"), HORIZONTAL_ALIGNMENT_CENTER)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.custom_minimum_size = Vector2(480.0, 0.0)
	box.add_child(subtitle)

	if not won:
		var tip_text: String
		if timeout:
			tip_text = "Не сиди в укрытии слишком долго — успей спасти нужное количество грибков из корзин до заката. Помни про передышку между спасениями."
		else:
			tip_text = "Прячься в кустах, не шурши рядом с грибниками и меняй укрытие, если тебя ищут."
		var tip := _make_label(tip_text, 15, Color(0.85, 0.90, 0.80, 0.78), HORIZONTAL_ALIGNMENT_CENTER)
		tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip.custom_minimum_size = Vector2(490.0, 0.0)
		box.add_child(tip)

	box.add_child(_make_spacer(4.0))
	var stats := _make_label(
		"Спасено: %d/%d      Замечен: %d раз      Время: %d сек" % [
			int(_current_data.get("rescued", 0)),
			int(_current_data.get("total", 3)),
			int(_current_data.get("spotted", 0)),
			int(_current_data.get("seconds", 0)),
		],
		16,
		Color(0.85, 0.90, 0.78, 0.78),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	box.add_child(stats)
	box.add_child(_make_spacer(4.0))

	var again_btn := _add_centered_button(box, "СЫГРАТЬ ЕЩЁ", true, func(): game.restart_game())
	var sound_btn := _add_centered_button(box, _sound_text(), false, func(): game.toggle_sound())
	_sound_buttons.append(sound_btn)
	_add_centered_button(box, "В МЕНЮ", false, func(): game.go_to_menu())
	again_btn.call_deferred("grab_focus")


func _build_center_card(border: Color, width: float) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(width, 0.0)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.07, 0.11, 0.09, 0.96), border, 18, 3))
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 42)
	margin.add_theme_constant_override("margin_right", 42)
	margin.add_theme_constant_override("margin_top", 34)
	margin.add_theme_constant_override("margin_bottom", 34)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	margin.add_child(box)
	return box


func _make_spacer(height: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0.0, height)
	return c


func _add_centered_button(parent: VBoxContainer, text: String, primary: bool, callback: Callable) -> Button:
	var b := _make_button(text, primary, callback, 340.0, 21)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(b)
	return b


func _make_label(text: String, size: int, color: Color, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _panel_style(bg: Color, border: Color, radius: int, border_width: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	return sb


func _button_style(bg: Color, border: Color, border_width: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb


func _make_button(text: String, primary: bool, callback: Callable, width: float = 320.0, font_size: int = 21) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 54.0)
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", font_size)

	var normal_bg: Color
	var hover_bg: Color
	var pressed_bg: Color
	var border: Color
	var font_col: Color
	if primary:
		normal_bg = Color("e0a63e")
		hover_bg = Color("f4c15c")
		pressed_bg = Color("c48a2d")
		border = Color("ffe6a8")
		font_col = Color("231a0c")
	else:
		normal_bg = Color(0.06, 0.14, 0.10, 0.86)
		hover_bg = Color(0.10, 0.22, 0.16, 0.94)
		pressed_bg = Color(0.04, 0.10, 0.07, 0.96)
		border = Color(0.95, 0.78, 0.42, 0.42)
		font_col = Color("f4ecd8")

	b.add_theme_stylebox_override("normal", _button_style(normal_bg, border, 2))
	b.add_theme_stylebox_override("hover", _button_style(hover_bg, border.lightened(0.15), 2))
	b.add_theme_stylebox_override("pressed", _button_style(pressed_bg, border, 2))
	b.add_theme_stylebox_override("disabled", _button_style(normal_bg.darkened(0.3), border.darkened(0.4), 2))
	var focus_style := _button_style(Color(0, 0, 0, 0), Color("fff4cf"), 3)
	focus_style.set_corner_radius_all(14)
	focus_style.set_expand_margin_all(3.0)
	b.add_theme_stylebox_override("focus", focus_style)

	b.add_theme_color_override("font_color", font_col)
	b.add_theme_color_override("font_hover_color", font_col.lightened(0.12) if not primary else Color("1a1207"))
	b.add_theme_color_override("font_pressed_color", font_col.darkened(0.1) if primary else Color("ffe9bd"))
	b.add_theme_color_override("font_focus_color", font_col)
	b.add_theme_color_override("font_hover_pressed_color", font_col)

	b.pressed.connect(func(): _activate(callback))
	return b


func _activate(callback: Callable) -> void:
	if game != null and game.audio != null and game.audio.enabled and callback.get_method() != "toggle_sound":
		game.audio.play("click", -5.0)
	callback.call()
