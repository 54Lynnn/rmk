extends Node

var particle_scenes: Dictionary = {}
var screen_shake_amount: float = 0.0
var screen_shake_duration: float = 0.0
var screen_shake_timer: float = 0.0

func _ready():
	process_mode = PROCESS_MODE_ALWAYS

func _process(delta):
	if screen_shake_timer > 0:
		screen_shake_timer -= delta
		if screen_shake_timer <= 0:
			screen_shake_amount = 0.0
			_update_camera_shake(null, Vector2.ZERO)
	else:
		if screen_shake_amount > 0:
			screen_shake_amount = max(0, screen_shake_amount - delta * 30)

func explode(position: Vector2, size: String = "medium", color: Color = Color.ORANGE):
	var count = 8
	if size == "small":
		count = 4
	elif size == "large":
		count = 20
	elif size == "huge":
		count = 40
	for i in range(count):
		_spawn_particle(position, color, size)

func _spawn_particle(position: Vector2, color: Color, size: String):
	var particle = Node2D.new()
	particle.position = position
	var sprite = Sprite2D.new()
	var size_val = 4.0
	match size:
		"small": size_val = 2.0
		"medium": size_val = 4.0
		"large": size_val = 8.0
		"huge": size_val = 16.0
	sprite.texture = _create_circle_texture(size_val, color)
	particle.add_child(sprite)
	add_child(particle)
	var tw = create_tween()
	var dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	var speed = randf_range(50, 200)
	var lifetime = randf_range(0.3, 1.0)
	particle.rotation = randf_range(0, 6.28)
	tw.tween_property(particle, "position", particle.position + dir * speed * lifetime, lifetime)
	tw.parallel().tween_property(sprite, "modulate", Color(color, 0), lifetime)
	tw.parallel().tween_property(particle, "scale", Vector2(0.1, 0.1), lifetime)
	tw.tween_callback(func(): particle.queue_free())

func _create_circle_texture(radius: float, color: Color) -> ImageTexture:
	var size = max(1, int(radius * 2))
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	for x in range(size):
		for y in range(size):
			var dx = x - radius
			var dy = y - radius
			var dist = sqrt(dx * dx + dy * dy)
			if dist <= radius:
				image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)

func spawn_smoke(position: Vector2, color: Color = Color(0.5, 0.5, 0.5, 0.5)):
	for i in range(5):
		var particle = Node2D.new()
		particle.position = position
		var sprite = Sprite2D.new()
		var r = randf_range(4, 12)
		sprite.texture = _create_circle_texture(r, color)
		particle.add_child(sprite)
		add_child(particle)
		var tw = create_tween()
		var dir = Vector2(randf_range(-0.5, 0.5), randf_range(-1, 0)).normalized()
		var speed = randf_range(20, 80)
		var lifetime = randf_range(0.5, 2.0)
		tw.tween_property(particle, "position", particle.position + dir * speed * lifetime, lifetime)
		tw.parallel().tween_property(sprite, "modulate", Color(color, 0), lifetime)
		tw.parallel().tween_property(particle, "scale", Vector2(3, 3), lifetime)
		tw.tween_callback(func(): particle.queue_free())

func spawn_debris(position: Vector2, count: int = 3):
	var colors = [Color.GRAY, Color.DIM_GRAY, Color.DARK_GRAY, Color.SILVER]
	for i in range(count):
		var particle = Node2D.new()
		particle.position = position
		var sprite = Sprite2D.new()
		var r = randf_range(2, 6)
		sprite.texture = _create_circle_texture(r, colors[randi() % colors.size()])
		particle.add_child(sprite)
		add_child(particle)
		var tw = create_tween()
		var dir = Vector2(randf_range(-1, 1), randf_range(-1.5, 0.5)).normalized()
		var speed = randf_range(100, 300)
		var lifetime = randf_range(0.5, 1.5)
		tw.tween_property(particle, "position", particle.position + dir * speed * lifetime, lifetime)
		tw.parallel().tween_property(particle, "rotation", randf_range(-6, 6), lifetime)
		tw.parallel().tween_property(sprite, "modulate", Color(1, 1, 1, 0), lifetime)
		tw.tween_callback(func(): particle.queue_free())

func screen_shake(amount: float, duration: float = 0.3):
	screen_shake_amount = max(screen_shake_amount, amount)
	screen_shake_duration = max(screen_shake_duration, duration)
	screen_shake_timer = duration
	_update_camera_shake(null, _get_shake_offset())

func _get_shake_offset() -> Vector2:
	if screen_shake_timer <= 0:
		return Vector2.ZERO
	var intensity = screen_shake_amount * (screen_shake_timer / screen_shake_duration)
	return Vector2(
		randf_range(-intensity, intensity),
		randf_range(-intensity, intensity)
	)

func _update_camera_shake(camera: Camera2D, offset: Vector2):
	var game_scene = get_tree().get_root().find_child("Game", true, false)
	if game_scene:
		var cam = game_scene.find_child("Camera2D", true, false)
		if cam and cam is Camera2D:
			cam.offset = _get_shake_offset() if screen_shake_timer > 0 else Vector2.ZERO

func spawn_trail(position: Vector2, color: Color = Color.WHITE):
	var particle = Node2D.new()
	particle.position = position
	var sprite = Sprite2D.new()
	sprite.texture = _create_circle_texture(2.0, color)
	particle.add_child(sprite)
	add_child(particle)
	var tw = create_tween()
	tw.tween_property(sprite, "modulate", Color(color, 0), 0.3)
	tw.parallel().tween_property(particle, "scale", Vector2(0.1, 0.1), 0.3)
	tw.tween_callback(func(): particle.queue_free())

func muzzle_flash(position: Vector2):
	var flash = Sprite2D.new()
	flash.texture = _create_circle_texture(8, Color.YELLOW)
	flash.position = position
	flash.material = ShaderMaterial.new()
	add_child(flash)
	var tw = create_tween()
	tw.tween_property(flash, "scale", Vector2(2, 2), 0.05)
	tw.tween_property(flash, "modulate", Color(1, 1, 1, 0), 0.1)
	tw.tween_callback(func(): flash.queue_free())

func big_explosion(position: Vector2):
	explode(position, "huge", Color.ORANGE_RED)
	explode(position, "large", Color.YELLOW)
	spawn_smoke(position, Color(0.3, 0.3, 0.3, 0.8))
	screen_shake(15.0, 0.5)
	var flash = Sprite2D.new()
	flash.texture = _create_circle_texture(30, Color.WHITE)
	flash.position = position
	flash.material = ShaderMaterial.new()
	add_child(flash)
	var tw = create_tween()
	tw.tween_property(flash, "scale", Vector2(5, 5), 0.1)
	tw.tween_property(flash, "modulate", Color(1, 1, 1, 0), 0.2)
	tw.tween_callback(func(): flash.queue_free())
