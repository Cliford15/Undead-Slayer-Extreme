extends Node2D

const WORLD_W := 3000.0
const WORLD_H := 3000.0

var player_scene   = preload("res://scenes/player.tscn")
var zombie_scene   = preload("res://scenes/zombie.tscn")
var upgrade_scene  = preload("res://scenes/upgrade_menu.tscn")

var player: Node = null
var game_over: bool = false

var spawn_timer: float = 0.0
var spawn_interval: float = 10
var wave_num: int = 1
var zombies_this_wave: int = 2

var hud_layer: CanvasLayer
var lbl_level: Label
var lbl_kills: Label
var lbl_wave: Label
var bar_hp_bg: ColorRect
var bar_hp: ColorRect
var bar_xp_bg: ColorRect
var bar_xp: ColorRect
var lbl_hp_text: Label
var kill_count: int = 0

func _ready() -> void:
	randomize()
	_build_world()
	_spawn_player()
	_build_hud()
	
func _build_world() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.04, 0.04)
	bg.size  = Vector2(WORLD_W, WORLD_H)
	bg.z_index = -10
	add_child(bg)

	# Grid drawn via a simple Node2D subclass inline
	var grid := _GridDrawer.new()
	grid.z_index = -9
	add_child(grid)

	# Border walls
	var borders := [
		[Vector2(0.0, -50.0),       Vector2(WORLD_W, 50.0)],
		[Vector2(0.0,  WORLD_H),    Vector2(WORLD_W, 50.0)],
		[Vector2(-50.0, 0.0),       Vector2(50.0, WORLD_H)],
		[Vector2(WORLD_W, 0.0),     Vector2(50.0, WORLD_H)],
	]
	for b in borders:
		var sb := StaticBody2D.new()
		sb.collision_layer = 1
		var cs := CollisionShape2D.new()
		var rs := RectangleShape2D.new()
		rs.size = b[1]
		cs.shape = rs
		cs.position = b[1] * 0.5
		sb.add_child(cs)
		sb.position = b[0]
		var cr := ColorRect.new()
		cr.color = Color(0.55, 0.07, 0.07)
		cr.size  = b[1]
		sb.add_child(cr)
		add_child(sb)

func _spawn_player() -> void:
	player = player_scene.instantiate()
	player.global_position = Vector2(WORLD_W * 0.5, WORLD_H * 0.5)
	add_child(player)
	player.connect("level_up", _on_level_up)
	player.connect("died",     _on_player_died)

	var cam := Camera2D.new()
	cam.limit_left   = 0
	cam.limit_top    = 0
	cam.limit_right  = int(WORLD_W)
	cam.limit_bottom = int(WORLD_H)
	player.add_child(cam)

func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 10
	add_child(hud_layer)

	lbl_level = _make_label(Vector2(12, 10), 22, Color.WHITE)
	lbl_kills = _make_label(Vector2(12, 40), 17, Color(0.80, 0.80, 0.80))
	lbl_wave  = _make_label(Vector2(12, 64), 17, Color(0.85, 0.85, 0.30))

	var vp := get_viewport().get_visible_rect().size
	var bw := 320.0
	var bx := (vp.x - bw) * 0.5

	bar_hp_bg   = _make_rect(Vector2(bx, vp.y - 58), Vector2(bw, 22), Color(0.18, 0.04, 0.04))
	bar_hp      = _make_rect(Vector2(bx, vp.y - 58), Vector2(bw, 22), Color(0.90, 0.20, 0.20))
	lbl_hp_text = _make_label(Vector2(bx, vp.y - 58), 14, Color.WHITE)
	lbl_hp_text.size = Vector2(bw, 22)
	lbl_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bar_xp_bg   = _make_rect(Vector2(bx, vp.y - 32), Vector2(bw, 12), Color(0.05, 0.08, 0.25))
	bar_xp      = _make_rect(Vector2(bx, vp.y - 32), Vector2(bw, 12), Color(0.30, 0.55, 1.00))

func _make_label(pos: Vector2, fsize: int, col: Color) -> Label:
	var lbl := Label.new()
	lbl.position = pos
	lbl.add_theme_font_size_override("font_size", fsize)
	lbl.add_theme_color_override("font_color", col)
	hud_layer.add_child(lbl)
	return lbl

func _make_rect(pos: Vector2, sz: Vector2, col: Color) -> ColorRect:
	var cr := ColorRect.new()
	cr.position = pos
	cr.size     = sz
	cr.color    = col
	hud_layer.add_child(cr)
	return cr

func _process(delta: float) -> void:
	if game_over:
		return
	if not is_instance_valid(player):
		return
	_update_hud()
	_tick_spawner(delta)

func _update_hud() -> void:
	var p := player
	lbl_level.text = "Level: %d" % p.level
	lbl_kills.text = "Kills: %d" % kill_count
	lbl_wave.text  = "Wave: %d"  % wave_num
	var bw := bar_hp_bg.size.x
	bar_hp.size.x    = bw * clampf(p.hp / p.max_hp, 0.0, 1.0)
	lbl_hp_text.text = "%d / %d HP" % [int(p.hp), int(p.max_hp)]
	bar_xp.size.x    = bw * clampf(float(p.xp) / float(p.xp_to_next), 0.0, 1.0)

func _tick_spawner(delta: float) -> void:
	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		_do_wave()
		wave_num += 1
		spawn_interval = maxf(0.55, spawn_interval - 0.04)
		if wave_num % 6 == 0:
			zombies_this_wave += 1

func _do_wave() -> void:
	var count := zombies_this_wave + int(wave_num / 6)
	for _i in range(count):
		_spawn_z(0)
	if wave_num % 3 == 0:
		_spawn_z(1)
	if wave_num % 10 == 0:
		_spawn_z(2)

func _spawn_z(type_idx: int) -> void:
	var z = zombie_scene.instantiate()
	z.zombie_type  = type_idx
	z.player_ref   = player
	z.wave_number  = wave_num
	z.global_position = _edge_pos()
	add_child(z)
	z.connect("died", _on_zombie_died.bind(z))

func _edge_pos() -> Vector2:
	var margin := 80.0
	match randi() % 4:
		0: return Vector2(randf_range(margin, WORLD_W - margin), margin)
		1: return Vector2(randf_range(margin, WORLD_W - margin), WORLD_H - margin)
		2: return Vector2(margin,           randf_range(margin, WORLD_H - margin))
		_: return Vector2(WORLD_W - margin, randf_range(margin, WORLD_H - margin))

func _on_zombie_died(zombie: Node) -> void:
	kill_count += 1
	if is_instance_valid(player):
		player.gain_xp(zombie.xp_reward)
	AudioManager.play_hit()

func _on_level_up(new_level: int) -> void:
	AudioManager.play_level_up()
	if new_level % 5 == 0:
		_show_upgrade_menu()

func _show_upgrade_menu() -> void:
	get_tree().paused = true
	var menu = upgrade_scene.instantiate()
	menu.process_mode = Node.PROCESS_MODE_ALWAYS
	menu.player_ref   = player
	menu.connect("upgrade_chosen", _on_upgrade_chosen)
	add_child(menu)
	hud_layer.hide()

func _on_upgrade_chosen(_id: String) -> void:
	hud_layer.show()
	get_tree().paused = false

func _on_player_died() -> void:
	game_over = true
	AudioManager.play_die()
	AudioManager.stop_music()
	var reached: int = 0
	if is_instance_valid(player):
		reached = player.get("level")
	if reached > Globals.high_score:
		Globals.high_score = reached
	_show_game_over(reached)

func _show_game_over(reached_level: int) -> void:
	var cl := CanvasLayer.new()
	cl.layer = 20
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(cl)

	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.65)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cl.add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cl.add_child(center)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	center.add_child(vbox)

	var add_lbl: Callable = func(txt: String, sz: int, col: Color) -> void:
		var lbl := Label.new()
		lbl.text = txt
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", sz)
		lbl.add_theme_color_override("font_color", col)
		vbox.add_child(lbl)

	add_lbl.call("GAME OVER",                                44, Color(1.0, 0.25, 0.25))
	add_lbl.call("Level Reached: %d" % reached_level,       26, Color.WHITE)
	add_lbl.call("Total Kills: %d" % kill_count,            20, Color(0.8, 0.8, 0.8))
	add_lbl.call("High Score: Level %d" % Globals.high_score, 20, Color(1.0, 0.85, 0.0))

	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 18)
	vbox.add_child(sp)

	var btn := Button.new()
	btn.text = "Back to Menu"
	btn.custom_minimum_size = Vector2(200, 50)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_size_override("font_size", 20)
	btn.pressed.connect(func():
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)
	vbox.add_child(btn)


# ── Inline grid drawer (no dynamic GDScript needed) ──────────────────────────
class _GridDrawer extends Node2D:
	func _draw() -> void:
		var c: Color = Color(0.18, 0.08, 0.08, 1.0)
		var gs  := 120.0
		var W   := 3000.0
		var H   := 3000.0
		var x   := 0.0
		while x <= W:
			draw_line(Vector2(x, 0.0), Vector2(x, H), c, 1.0)
			x += gs
		var y := 0.0
		while y <= H:
			draw_line(Vector2(0.0, y), Vector2(W, y), c, 1.0)
			y += gs
