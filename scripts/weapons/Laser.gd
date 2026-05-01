extends Node2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 1200.0
var damage: int = 3
var lifetime: float = 0.5
var beam_length: float = 1200.0

func _ready():
	_show_beam()

func _physics_process(delta):
	position += direction * speed * delta

func _show_beam():
	var line = Line2D.new()
	line.default_color = Color(1, 0.2, 0.1, 0.8)
	line.width = 4.0
	var end_pos = direction * beam_length
	line.points = [Vector2.ZERO, end_pos]
	line.z_index = 1
	add_child(line)
	var glow = Line2D.new()
	glow.default_color = Color(1, 0.5, 0.2, 0.3)
	glow.width = 12.0
	glow.points = [Vector2.ZERO, end_pos]
	glow.z_index = 0
	add_child(glow)
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, global_position + end_pos)
	query.collide_with_areas = true
	var result = space_state.intersect_ray(query)
	if result:
		var collider = result.collider
		if collider and collider.is_in_group("enemies"):
			if collider.has_method("take_damage"):
				collider.take_damage(damage)
			ParticleManager.explode(result.position, "medium", Color.ORANGE)
	var tw = create_tween()
	tw.tween_property(line, "modulate", Color(1, 1, 1, 0), 0.15)
	tw.parallel().tween_property(glow, "modulate", Color(1, 1, 1, 0), 0.15)
	tw.tween_callback(queue_free)
