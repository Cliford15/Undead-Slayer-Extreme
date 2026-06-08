extends CharacterBody2D

var char_names: Array = ["warrior", "ranger", "tank", "assassin", "mage"]
var max_hp: float = 100.0
var hp: float = 100.0
var move_speed: float = 200.0
var damage: float = 25.0
var fire_rate: float = 0.4
var bullet_speed: float = 520.0
var bullets_per_shot: int = 1
var damage_reduction: float = 0.0

var xp: int = 0
var level: int = 1
var xp_to_next: int = 20

var char_color: Color = Color(0.27, 0.51, 0.71)
var shoot_cooldown: float = 0.0
var is_dead: bool = false
var invincible_timer: float = 0.0

signal level_up(new_level: int)
signal died

var bullet_scene = preload("res://scenes/bullet.tscn")

func _ready() -> void:
	add_to_group("player")
	var stats = Globals.character_data[Globals.selected_character]
	max_hp       = stats["hp"]
	hp           = max_hp
	move_speed   = stats["speed"]
	damage       = stats["damage"]
	fire_rate    = stats["fire_rate"]
	char_color   = stats["color"]

	collision_layer = 2
	collision_mask  = 1

	var cs := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 20.0
	cs.shape = shape
	add_child(cs)

func _physics_process(delta: float) -> void:
	if invincible_timer > 0.0:
		invincible_timer -= delta
		if invincible_timer <= 0.0:
			modulate = Color(1.0, 1.0, 1.0, 1.0)
	if is_dead:
		return
	_move()
	_handle_shoot(delta)
	queue_redraw()

func _move() -> void:
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):    dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):  dir.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):  dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): dir.x += 1.0
	velocity = dir.normalized() * move_speed
	move_and_slide()
	_update_animation(dir)

func _update_animation(dir: Vector2) -> void:
	var char_name: String = char_names[Globals.selected_character]
	var anim_dir := "down"  # default when standing still

	if dir.length() > 0:
		if abs(dir.x) > abs(dir.y):
			anim_dir = "right" if dir.x > 0 else "left"
		else:
			anim_dir = "down" if dir.y > 0 else "up"

	var anim_name := "%s_%s" % [char_name, anim_dir]
	if $AnimatedSprite2D.animation != anim_name:
		$AnimatedSprite2D.play(anim_name)

func _handle_shoot(delta: float) -> void:
	shoot_cooldown -= delta
	if shoot_cooldown > 0.0:
		return
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		shoot_cooldown = fire_rate
		_fire()

func _fire() -> void:
	var dir := (get_global_mouse_position() - global_position).normalized()
	for i in range(bullets_per_shot):
		var b = bullet_scene.instantiate()
		b.global_position = global_position + dir * 26.0
		var spread := 0.0
		if bullets_per_shot > 1:
			spread = deg_to_rad((float(i) / float(bullets_per_shot - 1) - 0.5) * 22.0)
		b.direction = dir.rotated(spread)
		b.speed  = bullet_speed
		b.damage = damage
		get_tree().current_scene.add_child(b)
	AudioManager.play_shoot()

func take_damage(amount: float) -> void:
	if is_dead:
		return
	if invincible_timer > 0.0:
		return
	hp -= amount * (1.0 - damage_reduction)
	queue_redraw()
	if hp <= 0.0:
		hp = 0.0
		is_dead = true
		emit_signal("died")

func gain_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_next:
		xp -= xp_to_next
		_do_level_up()

func _do_level_up() -> void:
	level += 1
	xp_to_next = int(20.0 * pow(1.18, float(level - 1)))
	emit_signal("level_up", level)

func heal(amount: float) -> void:
	hp = minf(hp + amount, max_hp)
	queue_redraw()

func _draw() -> void:
	var bw := 50.0
	var bx := -bw * 0.5
	var by := -42.0
	draw_rect(Rect2(bx, by, bw, 7.0), Color(0.15, 0.04, 0.04))
	draw_rect(Rect2(bx, by, bw * clampf(hp / max_hp, 0.0, 1.0), 7.0), Color(0.2, 0.9, 0.2))
