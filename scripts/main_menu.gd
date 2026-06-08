extends Control

var selected_idx: int = 0
var char_panels: Array = []

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	# Background
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.12)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Centered layout
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	center.add_child(vbox)

	# Title
	var title := Label.new()
	title.text = "UNDEAD SLAYER EXTREME"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.92, 0.18, 0.18))
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "Survive as long as you can. Reach the highest level!"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(0.65, 0.65, 0.65))
	vbox.add_child(sub)

	var sp1 := Control.new()
	sp1.custom_minimum_size = Vector2(0, 10)
	vbox.add_child(sp1)

	var pick_lbl := Label.new()
	pick_lbl.text = "Choose Your Character"
	pick_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pick_lbl.add_theme_font_size_override("font_size", 22)
	pick_lbl.add_theme_color_override("font_color", Color.WHITE)
	vbox.add_child(pick_lbl)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 14)
	vbox.add_child(hbox)

	var chars := Globals.character_data
	for i in range(chars.size()):
		var c: Dictionary = chars[i]
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(115, 130)
		hbox.add_child(panel)
		char_panels.append(panel)

		var inner := VBoxContainer.new()
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		inner.add_theme_constant_override("separation", 6)
		panel.add_child(inner)

		var name_lbl := Label.new()
		name_lbl.text = c["name"]
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.add_theme_font_size_override("font_size", 15)
		name_lbl.add_theme_color_override("font_color", c["color"])
		inner.add_child(name_lbl)

		var stats_lbl := Label.new()
		stats_lbl.text = "HP: %d\nSPD: %d\nDMG: %d" % [int(c["hp"]), int(c["speed"]), int(c["damage"])]
		stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats_lbl.add_theme_font_size_override("font_size", 12)
		stats_lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
		inner.add_child(stats_lbl)

		var btn := Button.new()
		btn.text = "Pick"
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var ci := i
		btn.pressed.connect(func(): _select(ci))
		inner.add_child(btn)

	# High score
	var hs_lbl := Label.new()
	hs_lbl.text = "High Score: Level %d" % Globals.high_score
	hs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hs_lbl.add_theme_font_size_override("font_size", 19)
	hs_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))
	vbox.add_child(hs_lbl)

	# Controls hint
	var ctrl_lbl := Label.new()
	ctrl_lbl.text = "WASD / Arrow Keys: Move   |   Mouse: Aim   |   Left Click: Shoot"
	ctrl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ctrl_lbl.add_theme_font_size_override("font_size", 13)
	ctrl_lbl.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	vbox.add_child(ctrl_lbl)

	var start_btn := Button.new()
	start_btn.text = "START GAME"
	start_btn.custom_minimum_size = Vector2(220, 55)
	start_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start_btn.add_theme_font_size_override("font_size", 24)
	start_btn.pressed.connect(_start)
	vbox.add_child(start_btn)

	_select(0)

func _select(idx: int) -> void:
	selected_idx = idx
	Globals.selected_character = idx
	for i in range(char_panels.size()):
		if i == idx:
			char_panels[i].modulate = Globals.character_data[i]["color"].lightened(0.25)
		else:
			char_panels[i].modulate = Color.WHITE

func _start() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")
