extends Control
## In-game heads-up display drawn procedurally: title, timer, hiding status,
## suspicion meter and the control hint strip. Menus live in menu.gd.

var game
var _font: Font


func _ready() -> void:
	_font = ThemeDB.fallback_font
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _draw() -> void:
	if game == null or game.state == game.State.MENU:
		return
	var font := _font
	var vw := size.x
	var vh := size.y
	var right_x := vw - 276.0

	# Warm sunset tint creeping in toward the end of the round.
	if game.state == game.State.PLAYING:
		var elapsed: float = 1.0 - clampf(game.time_left / maxf(game.round_seconds, 1.0), 0.0, 1.0)
		if elapsed > 0.55:
			var t := (elapsed - 0.55) / 0.45
			draw_rect(Rect2(0.0, 0.0, vw, vh), Color(1.0, 0.42, 0.16, 0.11 * t))

	# Top bar.
	draw_rect(Rect2(0.0, 0.0, vw, 86.0), Color(0.06, 0.09, 0.08, 0.90))
	draw_line(Vector2(0.0, 86.0), Vector2(vw, 86.0), Color(0.95, 0.78, 0.42, 0.55), 2.0)

	# Title.
	draw_string(font, Vector2(36.0, 39.0), "MashRoom", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 26, Color("ffe9bd"))
	draw_string(font, Vector2(37.0, 64.0), "Грибной хоррор", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14, Color(0.85, 0.90, 0.78, 0.70))

	# Timer (centered on the actual viewport width, so ultra-wide phones stay balanced).
	var secs := int(ceil(maxf(game.time_left, 0.0)))
	var tstr := "%d:%02d" % [secs / 60, secs % 60]
	var tcol := Color("fff2d0")
	if game.state == game.State.PLAYING and secs <= 10:
		tcol = Color("ff7a5c")
	draw_string(font, Vector2(0.0, 46.0), tstr, HORIZONTAL_ALIGNMENT_CENTER, vw, 34, tcol)
	draw_string(font, Vector2(0.0, 68.0), "до заката", HORIZONTAL_ALIGNMENT_CENTER, vw, 14, Color(0.85, 0.90, 0.78, 0.75))

	# Friends rescued counter.
	var goal_count: int = game.required_rescues()
	var friends_done: bool = goal_count > 0 and game.rescued_count >= goal_count
	var friends_col := Color("8fe08a") if friends_done else Color("ffd98a")
	var friends_text := "СПАСЕНО: %d / %d" % [game.rescued_count, goal_count]
	var fpill := Rect2(330.0, 22.0, 230.0, 38.0)
	draw_rect(fpill, Color(friends_col.r, friends_col.g, friends_col.b, 0.14))
	draw_rect(fpill, Color(friends_col.r, friends_col.g, friends_col.b, 0.55), false, 2.0)
	draw_string(font, Vector2(fpill.position.x, 48.0), friends_text, HORIZONTAL_ALIGNMENT_CENTER, fpill.size.x, 18, friends_col)

	# Rescue cooldown bar under the friends pill.
	if game.rescue_cooldown > 0.001:
		var cd_frac: float = 1.0 - clampf(game.rescue_cooldown / maxf(game.rescue_cooldown_max, 0.01), 0.0, 1.0)
		draw_rect(Rect2(330.0, 68.0, 230.0, 7.0), Color(0.0, 0.0, 0.0, 0.45))
		draw_rect(Rect2(330.0, 68.0, 230.0 * cd_frac, 7.0), Color("9bd6ff"))

	# Status pill on the right edge.
	var hidden: bool = game.mushroom != null and game.mushroom.in_bush
	var moving: bool = game.mushroom != null and game.mushroom.is_moving
	var status_text := "НА ВИДУ"
	var status_col := Color("ffc857")
	if game.max_grab > 0.001:
		status_text = "СРЫВАЮТ!"
		status_col = Color("ff5a4a")
	elif game.is_being_chased():
		status_text = "ПОГОНЯ!"
		status_col = Color("ff6b5e")
	elif hidden and moving:
		status_text = "ШУРШИШЬ В КУСТАХ"
		status_col = Color("ffb347")
	elif hidden:
		status_text = "ТИХО В КУСТАХ"
		status_col = Color("8fe08a")

	var pill := Rect2(right_x, 22.0, 240.0, 38.0)
	draw_rect(pill, Color(status_col.r, status_col.g, status_col.b, 0.14))
	draw_rect(pill, Color(status_col.r, status_col.g, status_col.b, 0.55), false, 2.0)
	draw_string(font, Vector2(pill.position.x, 48.0), status_text, HORIZONTAL_ALIGNMENT_CENTER, pill.size.x, 17, status_col)

	var alert: float = clampf(maxf(game.max_suspicion, game.max_grab), 0.0, 1.0)
	draw_rect(Rect2(right_x, 68.0, 240.0, 7.0), Color(0.0, 0.0, 0.0, 0.45))
	if alert > 0.001:
		var alert_col := Color("ffd166").lerp(Color("ff4b3e"), alert)
		if game.max_grab > 0.001:
			alert_col = Color("ff4b3e")
		draw_rect(Rect2(right_x, 68.0, 240.0 * alert, 7.0), alert_col)

	# Rescue prompt near a trapped friend's basket (with cooldown between rescues).
	if game.state == game.State.PLAYING:
		# Spore-smoke ability indicator (desktop keyboard layout; touch uses its own button).
		if not game.touch_ui_active:
			var spore_cd: float = game.spore_cooldown
			var spore_ready: bool = spore_cd <= 0.001
			var ability_col := Color("9be08a") if spore_ready else Color("9bd6ff")
			var ab_rect := Rect2(24.0, vh - 90.0, 248.0, 44.0)
			draw_rect(ab_rect, Color(0.05, 0.09, 0.07, 0.90))
			draw_rect(ab_rect, Color(ability_col.r, ability_col.g, ability_col.b, 0.65), false, 2.0)
			var ab_title := "ДЫМ ИЗ СПОР: ГОТОВ" if spore_ready else "ДЫМ ИЗ СПОР: %d с" % int(ceil(spore_cd))
			draw_string(font, Vector2(ab_rect.position.x, ab_rect.position.y + 21.0), ab_title, HORIZONTAL_ALIGNMENT_CENTER, ab_rect.size.x, 16, ability_col)
			if spore_ready:
				draw_string(font, Vector2(ab_rect.position.x, ab_rect.position.y + 38.0), "ПРОБЕЛ / Q — выпустить", HORIZONTAL_ALIGNMENT_CENTER, ab_rect.size.x, 12, Color(0.86, 0.92, 0.82, 0.78))
			else:
				var spore_frac: float = 1.0 - clampf(spore_cd / maxf(game.spore_cooldown_max, 0.01), 0.0, 1.0)
				draw_rect(Rect2(ab_rect.position.x + 16.0, ab_rect.position.y + 31.0, ab_rect.size.x - 32.0, 6.0), Color(0.0, 0.0, 0.0, 0.5))
				draw_rect(Rect2(ab_rect.position.x + 16.0, ab_rect.position.y + 31.0, (ab_rect.size.x - 32.0) * spore_frac, 6.0), Color("9bd6ff"))

		if game.max_grab > 0.001:
			var wrect := Rect2(vw * 0.5 - 190.0, vh - 146.0, 380.0, 40.0)
			draw_rect(wrect, Color(0.16, 0.04, 0.04, 0.88))
			draw_rect(wrect, Color(1.0, 0.35, 0.30, 0.78), false, 2.0)
			draw_string(font, Vector2(wrect.position.x, wrect.position.y + 27.0), "ТЕБЯ СРЫВАЮТ! УБЕГАЙ!", HORIZONTAL_ALIGNMENT_CENTER, wrect.size.x, 20, Color("ff8a7a"))
		var nb = game.get_nearby_basket()
		if nb != null:
			var ring_center: Vector2 = nb.global_position + Vector2(0.0, -74.0)
			var progress: float = clampf(nb.rescue_progress, 0.0, 1.0)
			var cd: float = game.rescue_cooldown
			var cd_frac: float = clampf(1.0 - cd / maxf(game.rescue_cooldown_max, 0.01), 0.0, 1.0)
			draw_circle(ring_center, 16.0, Color(0.05, 0.09, 0.07, 0.88))

			var prompt_text := ""
			var bar_frac := 0.0
			var bar_col := Color("ffd166")
			if cd > 0.001:
				draw_arc(ring_center, 16.0, 0.0, TAU, 28, Color(0.0, 0.0, 0.0, 0.45), 5.0, true)
				draw_arc(ring_center, 16.0, -PI * 0.5, -PI * 0.5 + TAU * cd_frac, 28, Color("9bd6ff"), 5.0, true)
				draw_string(font, Vector2(ring_center.x, ring_center.y + 6.0), str(int(ceil(cd))), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 15, Color("d9f0ff"))
				prompt_text = "Передышка перед спасением: %d с" % int(ceil(cd))
				bar_frac = cd_frac
				bar_col = Color("9bd6ff")
			elif progress <= 0.001:
				draw_arc(ring_center, 16.0, 0.0, TAU, 28, Color(1.0, 0.85, 0.48, 0.92), 2.5, true)
				if game.touch_ui_active:
					prompt_text = "Удерживай «СПАСТИ» — освободить друга"
				else:
					draw_string(font, Vector2(ring_center.x, ring_center.y + 6.0), "E", HORIZONTAL_ALIGNMENT_CENTER, 0.0, 18, Color("ffe9bd"))
					prompt_text = "Удерживай E — освободить друга"
			else:
				draw_arc(ring_center, 16.0, 0.0, TAU, 28, Color(0.0, 0.0, 0.0, 0.45), 5.0, true)
				draw_arc(ring_center, 16.0, -PI * 0.5, -PI * 0.5 + TAU * progress, 28, Color("ffd166").lerp(Color("8fe08a"), progress), 5.0, true)
				prompt_text = "Освобождаем друга..."
				bar_frac = progress
				bar_col = Color("ffd166").lerp(Color("8fe08a"), progress)

			var prompt_rect := Rect2(vw * 0.5 - 190.0, vh - 94.0, 380.0, 46.0)
			draw_rect(prompt_rect, Color(0.05, 0.09, 0.07, 0.90))
			draw_rect(prompt_rect, Color(0.95, 0.78, 0.42, 0.65), false, 2.0)
			draw_string(font, Vector2(prompt_rect.position.x, prompt_rect.position.y + 21.0), prompt_text, HORIZONTAL_ALIGNMENT_CENTER, prompt_rect.size.x, 17, Color("ffe9bd"))
			draw_rect(Rect2(prompt_rect.position.x + 34.0, prompt_rect.position.y + 28.0, prompt_rect.size.x - 68.0, 7.0), Color(0.0, 0.0, 0.0, 0.5))
			draw_rect(Rect2(prompt_rect.position.x + 34.0, prompt_rect.position.y + 28.0, (prompt_rect.size.x - 68.0) * bar_frac, 7.0), bar_col)

		# Short positive toast (friend rescued, etc.).
		if game.toast_time > 0.0 and game.toast_text != "":
			var fade := clampf(game.toast_time / 0.5, 0.0, 1.0)
			var tw := font.get_string_size(game.toast_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 22).x
			var trect := Rect2(vw * 0.5 - tw * 0.5 - 24.0, 100.0, tw + 48.0, 42.0)
			draw_rect(trect, Color(0.05, 0.10, 0.08, 0.86 * fade))
			draw_rect(trect, Color(0.95, 0.85, 0.45, 0.62 * fade), false, 2.0)
			draw_string(font, Vector2(trect.position.x, trect.position.y + 28.0), game.toast_text, HORIZONTAL_ALIGNMENT_CENTER, trect.size.x, 22, Color(1.0, 0.94, 0.72, fade))

	# Bottom hint strip.
	draw_rect(Rect2(0.0, vh - 34.0, vw, 34.0), Color(0.05, 0.08, 0.07, 0.78))
	var hint_text := "WASD / стрелки — двигаться   •   E — спасти грибок   •   ПРОБЕЛ / Q — дым из спор   •   P — пауза   •   M — звук"
	if game.touch_ui_active:
		hint_text = "Джойстик слева — движение   •   «СПАСТИ» — удерживай у корзины   •   «ДЫМ» — оглушить грибника   •   Пауза — сверху справа"
	draw_string(font, Vector2(0.0, vh - 12.0), hint_text, HORIZONTAL_ALIGNMENT_CENTER, vw, 14, Color(0.90, 0.92, 0.82, 0.86))
