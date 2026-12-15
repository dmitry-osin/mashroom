extends Node2D
## Spore-smoke cloud: lingers in the air for 3 seconds and stuns any picker
## that enters (or is inside) its radius during that time.

const LIFETIME := 3.0

var active := true
var stunned_ids: Dictionary = {}
var _age := 0.0
var _sprite: Sprite2D


func _ready() -> void:
	add_to_group("spore_clouds")
	z_as_relative = true
	# Behind characters and baskets (but above the forest floor) so pickers stay readable.
	z_index = -1
	_sprite = Sprite2D.new()
	_sprite.name = "SmokeSprite"
	_sprite.texture = load("res://assets/sprites/spore_smoke.svg")
	_sprite.scale = Vector2(0.42, 0.42)
	_sprite.position = Vector2(0.0, -26.0)
	_sprite.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_sprite.rotation = randf_range(-0.25, 0.25)
	add_child(_sprite)


func _process(delta: float) -> void:
	_age += delta
	if _age >= LIFETIME:
		active = false
		queue_free()
		return
	if _sprite != null:
		var grow_t := clampf(_age / 0.38, 0.0, 1.0)
		var grow := 1.0 - pow(1.0 - grow_t, 3.0)
		var fade_start := LIFETIME - 0.8
		var fade_t := clampf((_age - fade_start) / 0.8, 0.0, 1.0)
		# The cloud's visible radius matches the bush-sized stun radius (~75 px).
		var scale_v := lerpf(0.42, 0.74, grow)
		if grow_t >= 1.0 and _age < fade_start:
			scale_v += sin(_age * 3.6) * 0.018
		scale_v += 0.08 * fade_t
		var alpha := 0.0
		if _age < 0.16:
			alpha = lerpf(0.0, 0.88, _age / 0.16)
		else:
			alpha = 0.88 * (1.0 - fade_t)
		_sprite.scale = Vector2(scale_v, scale_v)
		_sprite.modulate = Color(1.0, 1.0, 1.0, alpha)
		_sprite.rotation += delta * 0.16
