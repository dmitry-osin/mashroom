extends RefCounted
## Small drawing helpers shared by the procedural 2D art scripts.


static func ellipse_points(center: Vector2, radii: Vector2, segments: int = 24, rotation: float = 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(segments):
		var a := TAU * float(i) / float(segments)
		var p := Vector2(cos(a) * radii.x, sin(a) * radii.y)
		if rotation != 0.0:
			p = p.rotated(rotation)
		pts.append(center + p)
	return pts


static func draw_ellipse(canvas: CanvasItem, center: Vector2, radii: Vector2, color: Color, rotation: float = 0.0) -> void:
	canvas.draw_colored_polygon(ellipse_points(center, radii, 24, rotation), color)
