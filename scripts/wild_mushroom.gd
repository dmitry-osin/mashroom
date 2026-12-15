extends Node2D
## A small wild mushroom scattered around the glade. Gatherers spot it, run to it
## and put it in their basket; the player cannot pick these up.

const SPRITE_SCALE := 0.62
const SPRITE_BASE_Y := -22.3

var collected := false
var _sprite: Sprite2D
var _time := 0.0


func _ready() -> void:
	z_index = -1
	_time = randf() * TAU
	_sprite = Sprite2D.new()
	_sprite.name = "Body"
	_sprite.texture = load("res://assets/sprites/wild_mushroom.svg")
	_sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	_sprite.position = Vector2(0.0, SPRITE_BASE_Y)
	add_child(_sprite)


func _process(delta: float) -> void:
	if collected:
		return
	_time += delta
	if _sprite != null:
		_sprite.rotation = sin(_time * 1.5) * 0.035
	queue_redraw()


func _draw() -> void:
	if collected:
		return
	var pulse := 0.5 + 0.5 * sin(_time * 2.2)
	draw_circle(Vector2(0.0, -18.0), 31.0, Color(1.0, 0.84, 0.48, 0.035 + 0.03 * pulse))
	var spark := Vector2(14.0, -42.0 + sin(_time * 2.7) * 3.0)
	draw_circle(spark, 2.2 + pulse * 1.0, Color(1.0, 0.93, 0.65, 0.30 + 0.40 * pulse))
