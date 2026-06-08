extends CharacterBody2D

enum ZType { NORMAL, MINI_BOSS, BOSS }

var zombie_type: ZType = ZType.NORMAL
var player_ref: Node2D = null

var hp: float = 30.0
var max_hp: float = 30.0
var move_speed: float = 80.0
var dps: float = 8.0
var xp_reward: int = 10
var z_color: Color = Color(0.2, 0.7, 0.2)
var radius: float = 18.0
var wave_number: int = 1
var frozen: bool = false
var base_speed: float = 80.0

signal died

func _ready() -> void:
	add_to_group("zombies")
	collision_layer = 4
	collision_mask  = 5

	var wave_mult := 1.0 + wave_number * 0.04

	match zombie_type:
		ZType.NORMAL:
			max_hp    = 30.0 * wave_mult
			move_speed= 80.0 + wave_number * 1.2
			base_speed = move_speed
			dps       = 8.0
			xp_reward = 10
			z_color   = Color(0.2, 0.75, 0.2)
			radius    = 18.0
		ZType.MINI_BOSS:
			max_hp    = 220.0 * wave_mult
			move_speed= 55.0 + wave_number * 0.8
			base_speed = move_speed
			dps       = 20.0
			xp_reward = 65
			z_color   = Color(0.95, 0.50, 0.10)
			radius    = 30.0
		ZType.BOSS:
			max_hp    = 900.0 * wave_mult
			move_speed= 35.0 + wave_number * 0.5
			base_speed = move_speed
			dps       = 40.0
			xp_reward = 280
			z_color   = Color(0.85, 0.10, 0.10)
			radius    = 46.0

	hp = max_hp

	var cs := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = radius
	cs.shape = shape
	add_child(cs)

func _physics_process(delta: float) -> void:
	if frozen:
		velocity = Vector2.ZERO
		return
	if not is_instance_valid(player_ref):
		return

	var dir := (player_ref.global_position - global_position).normalized()
	velocity = dir * move_speed
	rotation = velocity.angle()
	move_and_slide()

	if global_position.distance_to(player_ref.global_position) < radius + 22.0:
		if player_ref.has_method("take_damage"):
			player_ref.take_damage(dps * delta)

	queue_redraw()

func take_damage(amount: float) -> void:
	hp -= amount
	if hp <= 0.0:
		hp = 0.0
		emit_signal("died")
		queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, z_color)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, z_color.darkened(0.35), 2.5)

	var eye_dist := radius * 0.38
	var eye_r    := radius * 0.18
	var eye_p_r  := radius * 0.09
	draw_circle(Vector2(eye_dist, -eye_dist * 0.45), eye_r, Color.WHITE)
	draw_circle(Vector2(eye_dist,  eye_dist * 0.45), eye_r, Color.WHITE)
	draw_circle(Vector2(eye_dist + eye_r * 0.4, -eye_dist * 0.45), eye_p_r, Color(0.7, 0.0, 0.0))
	draw_circle(Vector2(eye_dist + eye_r * 0.4,  eye_dist * 0.45), eye_p_r, Color(0.7, 0.0, 0.0))

	# HP bar above zombie
	var bw := radius * 2.6
	var bh := 6.0
	var bx := -bw * 0.5
	var by := -(radius + 14.0)
	draw_rect(Rect2(bx, by, bw, bh), Color(0.15, 0.04, 0.04))
	draw_rect(Rect2(bx, by, bw * clampf(hp / max_hp, 0.0, 1.0), bh), Color(0.9, 0.2, 0.2))
