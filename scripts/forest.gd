extends Node2D
## Forest glade built from SVG sprite assets. Owns the gameplay queries for
## hiding spots, tree collision, sight blocking and the drifting fireflies.

const WORLD_SIZE := Vector2(1280.0, 720.0)

## Trees are solid obstacles and block gatherers' line of sight.
## tone: 0 = pine green, 1 = autumn orange, 2 = blue spruce.
const TREES: Array = [
	{"pos": Vector2(95, 200), "r": 54.0, "tone": 0},
	{"pos": Vector2(170, 640), "r": 58.0, "tone": 2},
	{"pos": Vector2(620, 120), "r": 50.0, "tone": 0},
	{"pos": Vector2(1210, 190), "r": 56.0, "tone": 1},
	{"pos": Vector2(1180, 600), "r": 62.0, "tone": 0},
	{"pos": Vector2(700, 430), "r": 46.0, "tone": 2},
	{"pos": Vector2(330, 390), "r": 48.0, "tone": 1},
	{"pos": Vector2(970, 665), "r": 46.0, "tone": 0},
]

## Leafy bushes hide the mushroom while it stands inside them.
const BUSHES: Array = [
	{"pos": Vector2(250, 260), "r": 70.0},
	{"pos": Vector2(560, 280), "r": 72.0},
	{"pos": Vector2(930, 250), "r": 68.0},
	{"pos": Vector2(420, 610), "r": 70.0},
	{"pos": Vector2(800, 590), "r": 74.0},
	{"pos": Vector2(1110, 470), "r": 64.0},
]

const TREE_TEXTURES := {
	0: "res://assets/sprites/tree_pine.svg",
	1: "res://assets/sprites/tree_autumn.svg",
	2: "res://assets/sprites/tree_blue.svg",
}

var _time := 0.0
var _fireflies: Array = []
var _bg_sprite: Sprite2D = null


func _ready() -> void:
	_build_visuals()
	_build_fireflies()


func _build_visuals() -> void:
	var bg_tex: Texture2D = load("res://assets/sprites/forest_ground.svg")
	if bg_tex != null:
		var bg := Sprite2D.new()
		bg.name = "Ground"
		bg.texture = bg_tex
		bg.position = WORLD_SIZE * 0.5
		bg.scale = Vector2(WORLD_SIZE.x / float(bg_tex.get_width()), WORLD_SIZE.y / float(bg_tex.get_height()))
		bg.z_index = -10
		bg.top_level = true
		add_child(bg)
		_bg_sprite = bg
	else:
		var fallback := ColorRect.new()
		fallback.color = Color("1d3327")
		fallback.size = WORLD_SIZE
		fallback.z_index = -10
		add_child(fallback)

	var bush_tex: Texture2D = load("res://assets/sprites/bush.svg")
	if bush_tex != null:
		for b in BUSHES:
			var s := Sprite2D.new()
			s.texture = bush_tex
			s.position = b["pos"]
			s.scale = Vector2.ONE * (float(b["r"]) / 73.0)
			s.z_index = 0
			add_child(s)

	for t in TREES:
		var path: String = TREE_TEXTURES.get(int(t["tone"]), TREE_TEXTURES[0])
		var tree_tex: Texture2D = load(path)
		if tree_tex == null:
			continue
		var s := Sprite2D.new()
		s.texture = tree_tex
		s.position = t["pos"]
		s.scale = Vector2.ONE * (float(t["r"]) / 94.0)
		s.z_index = 1
		add_child(s)


func _build_fireflies() -> void:
	var tex: Texture2D = load("res://assets/sprites/firefly.svg")
	if tex == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in range(18):
		var s := Sprite2D.new()
		s.texture = tex
		s.z_as_relative = false
		s.z_index = 6
		add_child(s)
		var base := Vector2(rng.randf_range(50.0, 1230.0), rng.randf_range(110.0, 680.0))
		s.position = base
		var sc := rng.randf_range(0.35, 0.75)
		s.scale = Vector2.ONE * sc
		_fireflies.append({
			"node": s,
			"base": base,
			"scale": sc,
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(0.35, 0.85),
			"radius": rng.randf_range(8.0, 26.0),
		})


func _process(delta: float) -> void:
	if _fireflies.is_empty():
		return
	_time += delta
	for f in _fireflies:
		var node: Sprite2D = f["node"]
		var phase: float = f["phase"]
		var speed: float = f["speed"]
		var radius: float = f["radius"]
		node.position = f["base"] + Vector2(
			cos(_time * speed + phase) * radius,
			sin(_time * speed * 0.72 + phase * 1.3) * radius * 0.6
		)
		var pulse := 0.55 + 0.45 * sin(_time * 2.1 + phase)
		node.modulate = Color(1.0, 1.0, 0.85, 0.25 + 0.65 * pulse)
		node.scale = Vector2.ONE * (float(f["scale"]) * (0.85 + 0.25 * pulse))


func set_viewport_background(viewport_size: Vector2) -> void:
	if _bg_sprite == null or _bg_sprite.texture == null:
		return
	_bg_sprite.global_position = viewport_size * 0.5
	_bg_sprite.scale = Vector2(
		viewport_size.x / float(_bg_sprite.texture.get_width()),
		viewport_size.y / float(_bg_sprite.texture.get_height())
	)


func get_trees() -> Array:
	return TREES


func get_bushes() -> Array:
	return BUSHES


func is_in_bush(p: Vector2) -> bool:
	for b in BUSHES:
		var c: Vector2 = b["pos"]
		var r: float = float(b["r"]) * 0.90
		if p.distance_to(c) <= r:
			return true
	return false


func resolve_collision(p: Vector2, radius: float) -> Vector2:
	var out := p
	for t in TREES:
		var c: Vector2 = t["pos"]
		var rr: float = float(t["r"]) * 0.62 + radius
		var d := out - c
		var dist := d.length()
		if dist < rr:
			if dist < 0.001:
				out = c + Vector2(rr, 0.0)
			else:
				out = c + d / dist * rr
	return out


func segment_blocked(a: Vector2, b: Vector2) -> bool:
	for t in TREES:
		var c: Vector2 = t["pos"]
		var r: float = float(t["r"]) * 0.72
		if _point_segment_distance(c, a, b) <= r:
			return true
	return false


static func _point_segment_distance(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.0001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)
