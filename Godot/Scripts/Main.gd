extends Node3D

var player: ZeroHourPlayer
var progression: ZeroHourProgression
var hud_label: Label
var held_directions := {"left": false, "right": false, "forward": false, "back": false}

func _ready() -> void:
	_setup_input()
	_build_world()
	_spawn_player()
	_build_hud()

	progression = ZeroHourProgression.new()
	progression.name = "Progression"
	add_child(progression)
	_update_hud_progress()

	var update_checker := Node.new()
	update_checker.set_script(load("res://Scripts/UpdateChecker.gd"))
	update_checker.name = "UpdateChecker"
	update_checker.connect("update_available", _on_update_available)
	update_checker.connect("check_failed", _on_update_check_failed)
	add_child(update_checker)

func _setup_input() -> void:
	for action in ["move_left", "move_right", "move_forward", "move_back", "jump"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)

	var keys := {
		"move_left": KEY_A,
		"move_right": KEY_D,
		"move_forward": KEY_W,
		"move_back": KEY_S,
		"jump": KEY_SPACE
	}
	for action in keys:
		var key_event := InputEventKey.new()
		key_event.physical_keycode = keys[action]
		InputMap.action_add_event(action, key_event)

func _material(color: Color, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.55
	return material

func _build_world() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.45, 0.48, 0.53)
	environment.ambient_light_energy = 0.8
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.4
	add_child(sun)

	_box(Vector3(0.0, -0.5, 0.0), Vector3(42.0, 1.0, 42.0), Color(0.16, 0.19, 0.18))
	for index in range(12):
		var x := float(index % 4) * 8.0 - 12.0
		var z := float(index / 4) * 8.0 - 8.0
		_box(Vector3(x, 0.7, z), Vector3(2.8, 1.4, 1.0), Color(0.25, 0.28, 0.25))

	for index in range(5):
		_spawn_target(Vector3(-8.0 + float(index) * 4.0, 1.0, -14.0))

func _box(position: Vector3, dimensions: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = position

	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = dimensions
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = _material(color)
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = dimensions
	collision.shape = box_shape
	body.add_child(collision)
	add_child(body)

func _spawn_target(position: Vector3) -> void:
	var target := StaticBody3D.new()
	target.position = position
	target.set_script(load("res://Scripts/TrainingTarget.gd"))
	target.connect("target_destroyed", _on_target_destroyed)
	add_child(target)

func _spawn_player() -> void:
	player = ZeroHourPlayer.new()
	player.position = Vector3(0.0, 1.1, 10.0)
	add_child(player)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenDrag and player:
		var viewport_width := get_viewport().get_visible_rect().size.x
		if event.position.x > viewport_width * 0.45:
			player.apply_touch_look(event.relative)

func _set_direction(direction_name: String, pressed: bool) -> void:
	held_directions[direction_name] = pressed
	player.touch_move = Vector2(
		float(held_directions["right"]) - float(held_directions["left"]),
		float(held_directions["back"]) - float(held_directions["forward"])
	).normalized()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var panel := PanelContainer.new()
	panel.position = Vector2(18.0, 18.0)
	panel.add_theme_stylebox_override("panel", _hud_style())
	layer.add_child(panel)

	hud_label = Label.new()
	hud_label.text = "ZERO HOUR  |  TRAINING YARD"
	hud_label.add_theme_color_override("font_color", Color(0.92, 0.82, 0.52))
	hud_label.add_theme_font_size_override("font_size", 18)
	panel.add_child(hud_label)

	var move_specs := [
		["left", "◀", Vector2(28.0, 570.0)],
		["right", "▶", Vector2(168.0, 570.0)],
		["forward", "▲", Vector2(98.0, 500.0)],
		["back", "▼", Vector2(98.0, 640.0)]
	]
	for spec in move_specs:
		var move_button := Button.new()
		move_button.text = spec[1]
		move_button.size = Vector2(64.0, 64.0)
		move_button.position = spec[2]
		move_button.button_down.connect(_set_direction.bind(spec[0], true))
		move_button.button_up.connect(_set_direction.bind(spec[0], false))
		layer.add_child(move_button)

	var fire_button := Button.new()
	fire_button.text = "FIRE"
	fire_button.size = Vector2(120.0, 64.0)
	fire_button.position = Vector2(1080.0, 590.0)
	fire_button.pressed.connect(func(): player.shoot())
	layer.add_child(fire_button)

	var jump_button := Button.new()
	jump_button.text = "JUMP"
	jump_button.size = Vector2(110.0, 64.0)
	jump_button.position = Vector2(950.0, 590.0)
	jump_button.pressed.connect(func(): player.jump())
	layer.add_child(jump_button)

func _hud_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.05, 0.88)
	style.border_color = Color(0.72, 0.57, 0.22)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	return style

func _on_target_destroyed() -> void:
	if progression:
		progression.add_experience(25)
		_update_hud_progress()

func _update_hud_progress() -> void:
	if hud_label and progression:
		hud_label.text = "ZERO HOUR  |  TRAINING YARD\nLEVEL %d  |  %s  |  XP %d/%d" % [
			progression.level,
			progression.tier_for_level(),
			progression.experience,
			progression.xp_to_next_level()
		]

func _on_update_available(version: String, notes: String, download_url: String, force_update: bool) -> void:
	if hud_label:
		hud_label.text += "\nUPDATE AVAILABLE: %s" % version
	if download_url.is_empty():
		push_warning("ZERO HOUR update %s has no download URL. %s" % [version, notes])
	else:
		print("ZERO HOUR update available: %s | %s | %s | force=%s" % [version, notes, download_url, force_update])

func _on_update_check_failed(message: String) -> void:
	print("ZERO HOUR update check: ", message)
