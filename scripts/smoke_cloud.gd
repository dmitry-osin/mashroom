extends Node2D
## Expanding and fading spore-smoke puff spawned when the hero uses the ability.

const LIFETIME := 1.9

var _age := 0.0
var _sprite: Sprite2D


func _ready() -> void:
	z_as_relative = true
	# Behind characters and baskets (but above the forest floor) so the stunned picker stays readable.
	z_index = -1
	_sprite = Sprite2D.new()
	_sprite.name = "SmokeSprite"
	_sprite.texture = load("res://assets/sprites/spore_smoke.svg")
	_sprite.scale = Vector2(0.42, 0.42)
	_sprite.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_sprite.rotation = randf_range(-0.25, 0.25)
	add_child(_sprite)


func _process(delta: float) -> void:
	_age += delta
	if _sprite != null:
		var grow_t := clampf(_age / 0.42, 0.0, 1.0)
		var grow := 1.0 - pow(1.0 - grow_t, 3.0)
		# The cloud's visible radius matches the bush-sized stun radius (~75 px).
		var fade_t := clampf((_age - 0.8) / (LIFETIME - 0.8), 0.0, 1.0)
		var scale_v := lerpf(0.42, 0.74, grow) + 0.08 * fade_t
		var alpha := 0.0
		if _age < 0.16:
			alpha = lerpf(0.0, 0.88, _age / 0.16)
		else:
			alpha = 0.88 * clampf(1.0 - (_age - 0.9) / (LIFETIME - 0.9), 0.0, 1.0)
		_sprite.scale = Vector2(scale_v, scale_v)
		_sprite.modulate = Color(1.0, 1.0, 1.0, alpha)
		_sprite.rotation += delta * 0.16
	if _age >= LIFETIME:
		queue_free()
