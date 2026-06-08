extends CanvasLayer

var player_ref: Node = null
signal upgrade_chosen(upgrade_id: String)

var all_upgrades := [
	{"id": "atk",    "name": "Attack Up",    "desc": "+25% Damage",         "color": Color(1.00, 0.30, 0.30)},
	{"id": "spd",    "name": "Speed Up",     "desc": "+15% Move Speed",     "color": Color(0.30, 0.85, 0.30)},
	{"id": "hp",     "name": "Max HP Up",    "desc": "+70 Max HP & Heal",   "color": Color(0.25, 0.60, 1.00)},
	{"id": "multi",  "name": "Multi-Shot",   "desc": "+1 Bullet per Shot",  "color": Color(1.00, 0.80, 0.20)},
	{"id": "rapid",  "name": "Rapid Fire",   "desc": "+20% Fire Rate",      "color": Color(0.95, 0.50, 0.10)},
	{"id": "heal",   "name": "Full Heal",    "desc": "Restore 40% Max HP",  "color": Color(0.35, 0.90, 0.50)},
	{"id": "bspd",   "name": "Bullet Speed", "desc": "+25% Bullet Speed",   "color": Color(0.95, 0.95, 0.30)},
	{"id": "armor",  "name": "Tough Skin",   "desc": "-15% Damage Taken",   "color": Color(0.55, 0.55, 0.85)},
]

func _ready() -> void:
	layer = 15
	var picked := _pick_three()
	_build_ui(picked)

func _pick_three() -> Array:
	var pool := all_upgrades.duplicate(true)
	pool.shuffle()
	return pool.slice(0, 3)

func _build_ui(opts: Array) -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(0.0, 0.0, 0.0, 0.72)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)

	var root_ctrl := Control.new()
	root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root_ctrl)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_ctrl.add_child(center)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 24)
	center.add_child(vbox)

	var title := Label.new()
	title.text = "LEVEL UP!  Choose an Upgrade"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))
	vbox.add_child(title)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 24)
	vbox.add_child(hbox)

	for opt in opts:
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(200, 170)
		hbox.add_child(panel)

		var inner := VBoxContainer.new()
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		inner.add_theme_constant_override("separation", 10)
		panel.add_child(inner)

		var name_lbl := Label.new()
		name_lbl.text = opt["name"]
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.add_theme_font_size_override("font_size", 20)
		name_lbl.add_theme_color_override("font_color", opt["color"])
		inner.add_child(name_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = opt["desc"]
		desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc_lbl.add_theme_font_size_override("font_size", 15)
		desc_lbl.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
		inner.add_child(desc_lbl)

		var btn := Button.new()
		btn.text = "SELECT"
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		btn.custom_minimum_size = Vector2(120, 40)
		btn.add_theme_font_size_override("font_size", 16)
		var oid: String = opt["id"]
		btn.pressed.connect(func(): _apply(oid))
		inner.add_child(btn)

func _apply(id: String) -> void:
	if is_instance_valid(player_ref):
		var p := player_ref
		match id:
			"atk":   p.damage       *= 1.25
			"spd":   p.move_speed   *= 1.15
			"hp":
				p.max_hp += 70.0
				p.heal(70.0)
			"multi": p.bullets_per_shot = mini(p.bullets_per_shot + 1, 5)
			"rapid": p.fire_rate    *= 0.80
			"heal":  p.heal(p.max_hp * 0.40)
			"bspd":  p.bullet_speed *= 1.25
			"armor": p.damage_reduction = minf(p.damage_reduction + 0.15, 0.50)
	emit_signal("upgrade_chosen", id)
	queue_free()
