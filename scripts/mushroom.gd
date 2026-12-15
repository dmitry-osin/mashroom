extends Node2D
## The playable little fly agaric: cute, nervous, and very good at hiding in bushes.
## Uses SVG sprites with a touch of squash-and-stretch animation.

const WALK_SPEED := 205.0
const BUSH_SPEED := 135.0
const BODY_RADIUS := 18.0
const BOUNDS := Rect2(48.0, 108.0, 1184.0, 578.0)
const NOISE_RADIUS := 128.0
const NOISE_INTERVAL := 0.36
const BODY_BASE_Y := -42.9

var forest
var game
var in_bush := false
var facing := 1.0
var bob_time := 0.0
var is_moving := false
var touch_move := Vector2.ZERO

var _body: Sprite2D
var _cover: Sprite2D
var _noise_timer := 0.0
var _was_in_bush := false


func _ready() -> void:
	_body = Sprite2D.new()
	_body.name = "Body"
	_body.texture = load("res://assets/sprites/mushroom.svg")
	_body.scale = Vector2(0.66, 0.66)
	_body.position = Vector2(0.0, BODY_BASE_Y)
	add_child(_body)

	_cover = Sprite2D.new()
	_cover.name = "LeafCover"
	_cover.texture = load("res://assets/sprites/leaves_cover.svg")
	_cover.scale = Vector2(0.62, 0.62)
	_cover.position = Vector2(0.0, -14.0)
	_cover.visible = false
	add_child(_cover)


func reset_to(pos: Vector2) -> void:
	position = pos
	in_bush = false
	_was_in_bush = false
	is_moving = false
	bob_time = 0.0
	touch_move = Vector2.ZERO
	_noise_timer = 0.0
	modulate.a = 1.0
	if _body != null:
		_body.position = Vector2(0.0, BODY_BASE_Y)
		_body.rotation = 0.0
	if _cover != null:
		_cover.visible = false


func _physics_process(delta: float) -> void:
	if game == null or game.state != game.State.PLAYING:
		is_moving = false
		bob_time = 0.0
		_refresh_visuals(delta)
		return

	var dir := touch_move
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1.0
	if dir.length() > 1.0:
		dir = dir.normalized()

	is_moving = dir.length() > 0.01
	if is_moving:
		if absf(dir.x) > 0.1:
			facing = signf(dir.x)
		var move_speed := BUSH_SPEED if in_bush else WALK_SPEED
		bob_time += delta * (10.0 if in_bush else 14.0)
		var next := position + dir * move_speed * delta
		next.x = clampf(next.x, BOUNDS.position.x, BOUNDS.end.x)
		next.y = clampf(next.y, BOUNDS.position.y, BOUNDS.end.y)
		if forest != null:
			next = forest.resolve_collision(next, BODY_RADIUS)
		position = next
	else:
		bob_time = move_toward(bob_time, 0.0, delta * 8.0)

	if forest != null:
		in_bush = forest.is_in_bush(position)

	if in_bush and not _was_in_bush:
		_noise_timer = 0.0
		if game != null and game.audio != null:
			game.audio.play("hide", -7.0, randf_range(0.95, 1.1))
	_was_in_bush = in_bush

	# Rustling in the leaves while moving can draw nearby gatherers.
	if in_bush and is_moving:
		_noise_timer -= delta
		if _noise_timer <= 0.0:
			_noise_timer = NOISE_INTERVAL
			if game != null:
				game.emit_mushroom_noise(position, NOISE_RADIUS)
			if game != null and game.audio != null:
				game.audio.play("rustle", -8.0, randf_range(0.9, 1.15))
	else:
		_noise_timer = maxf(_noise_timer - delta, 0.0)

	_refresh_visuals(delta)


func _refresh_visuals(delta: float) -> void:
	var target_alpha := 0.72 if in_bush else 1.0
	modulate.a = move_toward(modulate.a, target_alpha, delta * 3.2)
	if _body != null:
		var bob := sin(bob_time) * 2.1 if is_moving else 0.0
		_body.position = Vector2(0.0, BODY_BASE_Y + bob)
		var target_rot := sin(bob_time * 0.5) * 0.055 if is_moving else 0.0
		_body.rotation = move_toward(_body.rotation, target_rot, delta * 6.0)
	if _cover != null:
		_cover.visible = in_bush
		var target_scale := 0.62 if in_bush else 0.56
		_cover.scale = _cover.scale.lerp(Vector2.ONE * target_scale, clampf(delta * 8.0, 0.0, 1.0))
