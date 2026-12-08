extends Button

const ACCENT := Color("#d1fa56")
const SURFACE := Color("#243639")

var caption: String
var photo: Texture2D
var selected := false
var motion: Tween
var card_scale := 1.0
var slide := 0.0

func _init(title: String, image: Texture2D) -> void:
	caption = title
	photo = image
	accessibility_name = title
	custom_minimum_size = Vector2(0, 122)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# Draw the animated face inside a fixed focus and mouse target.
	for state in ["normal", "hover", "pressed", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())

func set_selected(active: bool, direction := 0) -> void:
	selected = active
	if motion:
		motion.kill()
	card_scale = 1.0
	slide = 0.0
	if active and direction != 0:
		card_scale = 0.92
		slide = direction * 13.0
		motion = create_tween().set_parallel()
		motion.tween_method(set_card_scale, card_scale, 1.0, 0.42).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		motion.tween_method(set_slide, slide, 0.0, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	queue_redraw()

func set_card_scale(value: float) -> void:
	card_scale = value
	queue_redraw()

func set_slide(value: float) -> void:
	slide = value
	queue_redraw()

func _draw() -> void:
	var origin := size * (1.0 - card_scale) / 2.0 + Vector2(slide, 0)
	draw_set_transform(origin, 0, Vector2.ONE * card_scale)
	var bounds := Rect2(Vector2.ZERO, size)
	draw_rect(bounds, ACCENT if selected else SURFACE)
	var frame := Rect2(3, 3, size.x - 6, size.y - 42)
	# Crop the photo centrally while preserving its aspect ratio.
	var crop_size := frame.size * minf(photo.get_width() / frame.size.x, photo.get_height() / frame.size.y)
	var crop := Rect2((photo.get_size() - crop_size) / 2, crop_size)
	draw_texture_rect_region(photo, frame, crop)
	var ink := Color("#122124") if selected else Color.WHITE
	draw_string(get_theme_default_font(), Vector2(12, size.y - 10), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ink)
	if selected:
		var mark := Vector2(size.x - 22, size.y - 20)
		draw_polyline(PackedVector2Array([mark + Vector2(-6, 0), mark + Vector2(-2, 4), mark + Vector2(6, -5)]), ink, 2.5, true)
	if has_focus():
		draw_rect(bounds.grow(2), Color.WHITE, false, 2)
