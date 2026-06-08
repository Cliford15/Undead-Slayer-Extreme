extends Node

var _players: Dictionary = {}

func _ready() -> void:
	_make_player("shoot",   "res://audio/shoot.mp3",   false)
	_make_player("hit",     "res://audio/hit.mp3",     false)
	_make_player("die",     "res://audio/die.mp3",     false)
	_make_player("levelup", "res://audio/levelup.mp3", false)
	_make_player("music",   "res://audio/music.mp3",   true)

func _make_player(key: String, path: String, looping: bool) -> void:
	var p := AudioStreamPlayer.new()
	p.name = key
	add_child(p)
	_players[key] = p
	if ResourceLoader.exists(path):
		var s = load(path)
		if s != null:
			if looping and s.has_method("set_loop"):
				s.loop = true
			p.stream = s
			if looping:
				p.play()

func _do_play(key: String) -> void:
	var p = _players.get(key)
	if p and p.stream:
		p.play()

func play_shoot()    -> void: _do_play("shoot")
func play_hit()      -> void: _do_play("hit")
func play_die()      -> void: _do_play("die")
func play_level_up() -> void: _do_play("levelup")

func stop_music() -> void:
	var p = _players.get("music")
	if p:
		p.stop()
