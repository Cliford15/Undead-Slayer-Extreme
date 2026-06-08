extends Area2D

enum OrbType { WATER, LIGHT, ELECTRIC, ICE }

@export var orb_type: OrbType = OrbType.ICE
@export var cooldown_time: float = 30.0

var orb_sounds := {
	OrbType.WATER:    "res://audio/orb_water.mp3",
	OrbType.LIGHT:    "res://audio/orb_light.mp3",
	OrbType.ELECTRIC: "res://audio/orb_electric.mp3",
	OrbType.ICE:      "res://audio/orb_ice.mp3",
}
var is_available: bool = true
var effect_active: bool = false
var effect_timer: float = 0.0

var orb_names := {
	OrbType.WATER:    "water",
	OrbType.LIGHT:    "light",
	OrbType.ELECTRIC: "electric",
	OrbType.ICE:      "ice",
}

var effect_durations := {
	OrbType.WATER:    12.0,
	OrbType.LIGHT:    10.0,
	OrbType.ELECTRIC: 5.0,
	OrbType.ICE:      10.0,
}

@onready var anim_sprite := $AnimatedSprite2D
@onready var cooldown_timer := $CooldownTimer
@onready var pickup_sound := $PickupSound

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	cooldown_timer.wait_time = cooldown_time
	cooldown_timer.timeout.connect(_on_cooldown_finished)
	_play_idle()
	
	var sound_path: String = orb_sounds[orb_type]
	if ResourceLoader.exists(sound_path):
		pickup_sound.stream = load(sound_path)

func _process(delta: float) -> void:
	# Floating animation
	anim_sprite.position.y = sin(Time.get_ticks_msec() * 0.003) * 5.0

	if effect_active:
		effect_timer -= delta
		if effect_timer <= 0.0:
			_end_effect()

func _play_idle() -> void:
	var name: String = orb_names[orb_type]
	anim_sprite.play(name + "_idle")

func _play_cooldown() -> void:
	var name: String = orb_names[orb_type]
	anim_sprite.play(name + "_cooldown")

func _on_body_entered(body: Node) -> void:
	if not is_available:
		return
	if not body.is_in_group("player"):
		return
	_activate_effect(body)
	_start_cooldown()

func _activate_effect(player: Node) -> void:
	effect_active = true
	effect_timer = effect_durations[orb_type]

	match orb_type:
		OrbType.ICE:
			_freeze_zombies(true)

		OrbType.ELECTRIC:
			_electric_blast()

		OrbType.WATER:
			player.heal(player.max_hp * 0.5)
			_slow_zombies(0.4)

		OrbType.LIGHT:
			player.invincible_timer = effect_durations[OrbType.LIGHT]
			player.modulate = Color(1.5, 1.5, 0.5, 1.0)

func _end_effect() -> void:
	effect_active = false
	var player := get_tree().get_first_node_in_group("player")

	match orb_type:
		OrbType.ICE:
			_freeze_zombies(false)
		OrbType.WATER:
			_slow_zombies(1.0)
		OrbType.LIGHT:
			if is_instance_valid(player):
				player.modulate = Color(1.0, 1.0, 1.0, 1.0)

func _start_cooldown() -> void:
	is_available = false
	_play_cooldown()
	cooldown_timer.start()
	pickup_sound.play()

func _on_cooldown_finished() -> void:
	is_available = true
	_play_idle()

# ── Orb Effects ──────────────────────────────────────────
func _freeze_zombies(freeze: bool) -> void:
	var zombies := get_tree().get_nodes_in_group("zombies")
	for z in zombies:
		if is_instance_valid(z):
			z.frozen = freeze

func _slow_zombies(multiplier: float) -> void:
	var zombies := get_tree().get_nodes_in_group("zombies")
	for z in zombies:
		if is_instance_valid(z):
			z.move_speed = z.base_speed * multiplier

func _electric_blast() -> void:
	var zombies := get_tree().get_nodes_in_group("zombies")
	for z in zombies:
		if is_instance_valid(z):
			if z.zombie_type == 0:
				z.take_damage(9999.0)
			else:
				z.take_damage(z.max_hp * 0.6)
