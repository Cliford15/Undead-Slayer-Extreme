extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 520.0
var damage: float = 25.0
var lifetime: float = 1.6
var trail: Array = []

func _ready() -> void:
	collision_layer = 8
	collision_mask  = 4
	var cs := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 5.0
	cs.shape = shape
	add_child(cs)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
	
	# Store trail positions (in local space)
	trail.append(Vector2.ZERO)
	if trail.size() > 10:
		trail.pop_front()
	
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("zombies"):
		body.take_damage(damage)
		queue_free()

func _draw() -> void:
	# Draw trail
	for i in range(trail.size()):
		var alpha: float = float(i) / float(trail.size())
		var size: float  = lerp(1.0, 5.0, float(i) / float(trail.size()))
		var trail_pos: Vector2 = -direction * float(trail.size() - i) * 4.0
		draw_circle(trail_pos, size, Color(1.0, 0.6, 0.1, alpha * 0.4))

	# Outer glow
	draw_circle(Vector2.ZERO, 12.0, Color(1.0, 0.8, 0.2, 0.15))
	draw_circle(Vector2.ZERO, 9.0,  Color(1.0, 0.7, 0.1, 0.25))

	# Mid glow
	draw_circle(Vector2.ZERO, 6.5, Color(1.0, 0.5, 0.05, 0.6))

	# Bright core
	draw_circle(Vector2.ZERO, 4.0, Color(1.0, 0.95, 0.6, 1.0))
	draw_circle(Vector2.ZERO, 2.0, Color(1.0, 1.0, 1.0, 1.0))

	# Arrow tip pointing in direction of travel
	var tip   := direction * 10.0
	var left  := direction.rotated(deg_to_rad(140.0)) * 6.0
	var right := direction.rotated(deg_to_rad(-140.0)) * 6.0
	draw_colored_polygon(
		PackedVector2Array([tip, left, right]),
		Color(1.0, 0.85, 0.3, 0.9)
	)
