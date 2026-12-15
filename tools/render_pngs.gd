extends SceneTree
## Rasterizes the SVG icon/splash sources into PNG files used by desktop and Android.
## Run with: godot --headless --path . --script res://tools/render_pngs.gd

func _initialize() -> void:
	_render("res://icon.svg", "res://assets/ui/icon_main_192.png", 192.0 / 512.0)
	_render("res://assets/ui/icon_adaptive_fg.svg", "res://assets/ui/icon_adaptive_fg_432.png", 1.0)
	_render("res://assets/ui/icon_adaptive_bg.svg", "res://assets/ui/icon_adaptive_bg_432.png", 1.0)
	_render("res://assets/ui/splash.svg", "res://assets/ui/splash.png", 1.0)
	quit()


func _render(src: String, dst: String, scale: float) -> void:
	var svg := FileAccess.get_file_as_string(src)
	if svg.is_empty():
		push_error("Cannot read " + src)
		return
	var img := Image.new()
	var err := img.load_svg_from_buffer(svg.to_utf8_buffer(), scale)
	if err != OK:
		push_error("SVG load failed: %s (%s)" % [src, err])
		return
	var save_err := img.save_png(dst)
	if save_err != OK:
		push_error("PNG save failed: %s (%s)" % [dst, save_err])
		return
	print("Rendered ", dst, " ", img.get_width(), "x", img.get_height())
