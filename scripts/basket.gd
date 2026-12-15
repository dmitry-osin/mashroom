extends Node2D
## A wicker basket assigned to one picker. It starts empty; pickers deposit wild
## mushrooms here (mushroom icon + count appear), and the player holds E nearby
## to free one mushroom at a time.

const SPRITE_SCALE := 0.82
const SPRITE_BASE_Y := -46.7
const TEX_EMPTY := "res://assets/sprites/basket_empty.svg"
const TEX_FILLED := "res://assets/sprites/friend_basket.svg"

var mushroom_count := 0
var rescue_progress := 0.0
var owner_index := -1
var owner_name := ""
var owner_color := Color("ffe9bd")

var _sprite: Sprite2D
var _count_label: Label
var _owner_label: Label
var _time := 0.0
var _tex_empty: Texture2D
var _tex_filled: Texture2D


func _ready() -> void:
	_tex_empty = load(TEX_EMPTY)
	_tex_filled = load(TEX_FILLED)

	_sprite = Sprite2D.new()
	_sprite.name = "BasketBody"
	_sprite.texture = _tex_empty
	_sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	_sprite.position = Vector2(0.0, SPRITE_BASE_Y)
	add_child(_sprite)

	_count_label = Label.new()
	_count_label.name = "MushroomCount"
	_count_label.text = ""
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count_label.position = Vector2(-22.0, -126.0)
	_count_label.size = Vector2(44.0, 30.0)
	_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_count_label.add_theme_font_size_override("font_size", 20)
	_count_label.add_theme_constant_override("outline_size", 8)
	_count_label.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.07, 0.96))
	_count_label.add_theme_color_override("font_color", Color("ffe08a"))
	_count_label.z_index = 2
	_count_label.visible = false
	add_child(_count_label)

	_owner_label = Label.new()
	_owner_label.name = "OwnerName"
	_owner_label.text = owner_name
	_owner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_owner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_owner_label.position = Vector2(-80.0, 4.0)
	_owner_label.size = Vector2(160.0, 22.0)
	_owner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_owner_label.add_theme_font_size_override("font_size", 13)
	_owner_label.add_theme_constant_override("outline_size", 5)
	_owner_label.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.07, 0.92))
	_owner_label.add_theme_color_override("font_color", owner_color.lightened(0.35))
	_owner_label.z_index = 1
	add_child(_owner_label)

	reset_basket()


func reset_basket() -> void:
	mushroom_count = 0
	rescue_progress = 0.0
	_time = 0.0
	if _sprite != null:
		_sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	_refresh_visuals()


func add_mushroom(amount: int = 1) -> void:
	if amount <= 0:
		return
	mushroom_count += amount
	rescue_progress = 0.0
	_refresh_visuals()
	_pop()


func remove_mushroom() -> int:
	if mushroom_count <= 0:
		return 0
	mushroom_count -= 1
	rescue_progress = 0.0
	_refresh_visuals()
	return mushroom_count


func is_empty() -> bool:
	return mushroom_count <= 0


func _refresh_visuals() -> void:
	var has_mushrooms := mushroom_count > 0
	if _sprite != null:
		_sprite.texture = _tex_filled if has_mushrooms else _tex_empty
		_sprite.modulate = Color(1.0, 1.0, 1.0, 1.0 if has_mushrooms else 0.92)
	if _count_label != null:
		_count_label.visible = has_mushrooms
		_count_label.text = str(mushroom_count) if has_mushrooms else ""
	queue_redraw()


func _pop() -> void:
	if _sprite == null:
		return
	_sprite.scale = Vector2(SPRITE_SCALE * 1.14, SPRITE_SCALE * 0.92)
	var tw := create_tween()
	tw.tween_property(_sprite, "scale", Vector2(SPRITE_SCALE, SPRITE_SCALE), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if mushroom_count <= 0:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	if mushroom_count <= 0:
		return
	var pulse := 0.5 + 0.5 * sin(_time * 2.4)
	var center := Vector2(0.0, -38.0)
	draw_circle(center, 54.0, Color(1.0, 0.82, 0.38, 0.045 + 0.035 * pulse))
	draw_arc(center, 49.0, 0.0, TAU, 36, Color(1.0, 0.86, 0.52, 0.16 + 0.14 * pulse), 2.0, true)
	# Little floating sparkle above the basket.
	var spark := 0.5 + 0.5 * sin(_time * 3.1)
	var sp := Vector2(24.0, -84.0 + sin(_time * 2.0) * 3.0)
	draw_circle(sp, 3.2 + spark * 1.2, Color(1.0, 0.92, 0.62, 0.35 + 0.45 * spark))
	draw_circle(sp, 1.4, Color("fff8d8"))
