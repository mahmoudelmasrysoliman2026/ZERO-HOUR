extends Node3D

var player: ZeroHourPlayer
var progression: ZeroHourProgression
var hud_label: Label
var target_count := 5
var held_directions := {"left": false, "right": false, "forward": false, "back": false}

func _ready() -> void:
	_setup_input()
	_build_world()
	_spawn_player()
	_build_hud()
	progression = ZeroHourProgression.new()
	progression.name = "Progression"
	add_child(progression)

func _setup_input() -> void:
	for action in ["move_left", "move_right", "move_forward", "move_back", "jump", "fire"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var keys := {"move_left": KEY_A, "move_right": KEY_D, "move_forward": KEY_W, "move_back": KEY_S, "jump": KEY_SPACE}
	for action in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = keys[action]
		InputMap.action_add_event(action, ev)
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("fire", mouse)

func _material(color: Color, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = 0.55
	return m

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.45, 0.48, 0.53)
	environment.ambient_light_energy = 0.8
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.4
	add_child(sun)
	_box(Vector3(0, -0.5, 0), Vector3(42, 1, 42), Color(0.16, 0.19, 0.18))
	for i in range(12):
		var x := float(i % 4) * 8.0 - 12.0
		var z := float(i / 4) * 8.0 - 8.0
		_box(Vector3(x, 0.7, z), Vector3(2.8, 1.4, 1.0), Color(0.25, 0.28, 0.25))
	for i in range(5):
		_spawn_target(Vector3(-8 + i * 4, 1.0, -14))

func _box(pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _material(color)
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _spawn_target(pos: Vector3) -> void:
	var target := StaticBody3D.new()
	target.position = pos
	target.set_script(load("res://Scripts/TrainingTarget.gd"))
	add_child(target)

func _spawn_player() -> void:
	player = ZeroHourPlayer.new()
	player.position = Vector3(0, 1.1, 10)
	add_child(player)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenDrag and player:
		player.apply_touch_look(event.relative)

func _set_direction(name: String, pressed: bool) -> void:
	held_directions[name] = pressed
	player.touch_move = Vector2(
		float(held_directions["right"]) - float(held_directions["left"]),
		float(held_directions["back"]) - float(held_directions["forward"])
	).normalized()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.add_theme_stylebox_override("panel", _hud_style())
	layer.add_child(panel)
	hud_label = Label.new()
	hud_label.text = "ZERO HOUR  |  TRAINING YARD\nWASD: Move   Mouse: Aim   Click: Fire   Space: Jump"
	hud_label.add_theme_color_override("font_color", Color(0.92, 0.82, 0.52))
	hud_label.add_theme_font_size_override("font_size", 18)
	panel.add_child(hud_label)
	var move_specs := [
		["left", "◀", Vector2(28, 570)],
		["right", "▶", Vector2(168, 570)],
		["forward", "▲", Vector2(98, 500)],
		["back", "▼", Vector2(98, 640)]
	]
	for spec in move_specs:
		var move_button := Button.new()
		move_button.text = spec[1]
		move_button.size = Vector2(64, 64)
		move_button.position = spec[2]
		move_button.button_down.connect(_set_direction.bind(spec[0], true))
		move_button.button_up.connect(_set_direction.bind(spec[0], false))
		layer.add_child(move_button)
	var fire_button := Button.new()
	fire_button.text = "FIRE"
	fire_button.size = Vector2(120, 64)
	fire_button.position = Vector2(1080, 590)
	fire_button.pressed.connect(func(): player.shoot())
	layer.add_child(fire_button)
	var jump_button := Button.new()
	jump_button.text = "JUMP"
	jump_button.size = Vector2(110, 64)
	jump_button.position = Vector2(950, 590)
	jump_button.pressed.connect(func(): player.velocity.y = 4.5)
	layer.add_child(jump_button)

func _hud_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.05, 0.88)
	style.border_color = Color(0.72, 0.57, 0.22)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style
