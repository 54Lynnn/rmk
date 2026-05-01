extends Label

var float_speed: float = 100.0
var lifetime: float = 1.5
var fade_speed: float = 1.0

func _ready():
	z_index = 100
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func setup(score: int, pos: Vector2, color: Color = Color.YELLOW):
	text = "+" + str(score)
	position = pos
	modulate = color
	add_theme_font_size_override("font_size", 24)
	add_theme_color_override("font_color", color)
	add_theme_color_override("font_outline_color", Color.BLACK)
	add_theme_constant_override("outline_size", 2)

func _process(delta):
	position.y -= float_speed * delta
	lifetime -= delta
	modulate.a = lifetime / 1.5
	if lifetime <= 0:
		queue_free()
