extends Node3D

var player: Node3D
var scare_timer := 0.0
var message_label: Label
var xr_started := false

func _ready() -> void:
	_start_openxr()
	add_to_group("game")
	_build_world()
	player = get_node("Player")
	player.add_to_group("player")
	var creature := get_node("Creature")
	creature.player = player
	creature.add_to_group("creature")

func _start_openxr() -> void:
	var xr_interface := XRServer.find_interface("OpenXR")
	if xr_interface == null:
		push_error("OpenXR interface was not found. This build will not enter immersive VR.")
		return
	if not xr_interface.is_initialized():
		xr_started = xr_interface.initialize()
	else:
		xr_started = true
	if xr_started:
		get_viewport().use_xr = true
		print("THE HOLLOW: OpenXR initialized; immersive rendering enabled.")
	else:
		push_error("OpenXR failed to initialize. Check the Quest OpenXR runtime and Android export settings.")

func _process(delta: float) -> void:
	scare_timer += delta
	if scare_timer > 19.0:
		scare_timer = 0.0
		_flicker_lights()

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.12, 0.16, 0.14)
	environment.ambient_light_energy = 0.22
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.08, 0.11, 0.09)
	environment.fog_density = 0.035
	env.environment = environment
	add_child(env)

	var floor_body := StaticBody3D.new()
	floor_body.name = "ForestGround"
	add_child(floor_body)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(70, 70)
	floor_mesh.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.055, 0.075, 0.055)
	ground_mat.roughness = 1.0
	floor_mesh.material_override = ground_mat
	floor_body.add_child(floor_mesh)
	var floor_collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(70, 0.2, 70)
	floor_collision.shape = box
	floor_collision.position.y = -0.12
	floor_body.add_child(floor_collision)

	for i in range(48):
		var angle := randf() * TAU
		var radius := randf_range(5.0, 29.0)
		var pos := Vector3(cos(angle) * radius, 0, sin(angle) * radius)
		if pos.distance_to(Vector3(0, 0, 3)) < 4.0:
			continue
		_make_tree(pos, randf_range(0.7, 1.4))

	_make_building(Vector3(0, 0, -13))
	_make_building(Vector3(12, 0, -4))
	_add_light(Vector3(0, 4, -7), Color(0.55, 0.08, 0.035), 3.2)

func _make_tree(pos: Vector3, scale_factor: float) -> void:
	var trunk := StaticBody3D.new()
	trunk.position = pos
	add_child(trunk)
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.22 * scale_factor
	cylinder.bottom_radius = 0.38 * scale_factor
	cylinder.height = 4.8 * scale_factor
	var mesh := MeshInstance3D.new()
	mesh.mesh = cylinder
	mesh.position.y = cylinder.height * 0.5
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.07, 0.045, 0.03)
	mesh.material_override = mat
	trunk.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.32 * scale_factor
	shape.height = cylinder.height
	collision.shape = shape
	collision.position.y = cylinder.height * 0.5
	trunk.add_child(collision)
	var crown := MeshInstance3D.new()
	var cone := SphereMesh.new()
	cone.radius = 1.8 * scale_factor
	cone.height = 3.2 * scale_factor
	crown.mesh = cone
	crown.position.y = 4.1 * scale_factor
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.018, 0.045, 0.025)
	crown.material_override = leaves
	trunk.add_child(crown)

func _make_building(pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	add_child(body)
	var mesh := MeshInstance3D.new()
	var cube := BoxMesh.new()
	cube.size = Vector3(7, 4.5, 6)
	mesh.mesh = cube
	mesh.position.y = 2.25
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.10, 0.12, 0.10)
	mesh.material_override = mat
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = cube.size
	collision.shape = shape
	collision.position.y = 2.25
	body.add_child(collision)
	_add_light(pos + Vector3(0, 3.7, 3.2), Color(0.35, 0.16, 0.07), 2.4)

func _add_light(pos: Vector3, color: Color, energy: float) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = 13
	add_child(light)

func _flicker_lights() -> void:
	for light in get_children():
		if light is OmniLight3D:
			light.visible = false
			await get_tree().create_timer(randf_range(0.12, 0.35)).timeout
			light.visible = true

func caught() -> void:
	if message_label != null:
		return
	message_label = Label.new()
	message_label.text = "IT FOUND YOU"
	message_label.add_theme_font_size_override("font_size", 54)
	message_label.add_theme_color_override("font_color", Color(0.85, 0.04, 0.02))
	var canvas := CanvasLayer.new()
	add_child(canvas)
	canvas.add_child(message_label)
	message_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
