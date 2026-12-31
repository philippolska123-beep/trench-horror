extends Node3D

const MUD_TEXTURE = preload("res://assets/textures/mud.png")
const WOOD_TEXTURE = preload("res://assets/textures/wood.png")
const METAL_TEXTURE = preload("res://assets/textures/metal.png")

var mud_material: StandardMaterial3D
var wood_material: StandardMaterial3D
var metal_material: StandardMaterial3D
var fabric_material: StandardMaterial3D
var paper_material: StandardMaterial3D
var filter_material: StandardMaterial3D

func _ready() -> void:
	mud_material = make_material(Color(0.20, 0.17, 0.13), "mud", 11)
	wood_material = make_material(Color(0.36, 0.23, 0.12), "wood", 22)
	metal_material = make_material(Color(0.28, 0.30, 0.31), "metal", 33)
	metal_material.metallic = 0.65
	metal_material.roughness = 0.5
	fabric_material = make_material(Color(0.20, 0.22, 0.19), "fabric", 44)
	paper_material = make_material(Color(0.75, 0.72, 0.62), "paper", 55)
	filter_material = make_material(Color(0.30, 0.20, 0.12), "filter", 66)

	build_environment()
	build_trench()
	build_props()
	build_camera()

func make_texture(base_color: Color, kind: String, seed_value: int) -> ImageTexture:
	var texture_size := 64
	var image := Image.create(texture_size, texture_size, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	for y in range(texture_size):
		for x in range(texture_size):
			var variation := rng.randf_range(-0.04, 0.04)
			if kind == "wood":
				variation += sin(float(x) * 0.45 + sin(float(y) * 0.12) * 2.0) * 0.08
			elif kind == "metal":
				variation += sin(float(y) * 0.7) * 0.025
				if (x * 7 + y * 11) % 53 == 0:
					variation += 0.12
			elif kind == "fabric":
				if (x + y) % 4 == 0:
					variation += 0.035
				elif (x - y + texture_size) % 4 == 0:
					variation -= 0.025
			else:
				variation += sin(float(x) * 0.2) * cos(float(y) * 0.17) * 0.025

			var r := clampf(base_color.r + variation, 0.0, 1.0)
			var g := clampf(base_color.g + variation * 0.85, 0.0, 1.0)
			var b := clampf(base_color.b + variation * 0.7, 0.0, 1.0)
			image.set_pixel(x, y, Color(r, g, b, 1.0))

	return ImageTexture.create_from_image(image)

func make_material(base_color: Color, kind: String, seed_value: int) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1, 1, 1, 1)
	match kind:
		"mud":
			material.albedo_texture = MUD_TEXTURE
		"wood":
			material.albedo_texture = WOOD_TEXTURE
		"metal":
			material.albedo_texture = METAL_TEXTURE
		_:
			material.albedo_texture = make_texture(base_color, kind, seed_value)
	material.roughness = 0.85
	return material

func build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.025, 0.03, 0.04, 1)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.35, 0.38, 0.45, 1)
	environment.ambient_light_energy = 0.35
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.30, 0.33, 0.38, 1)
	environment.fog_light_energy = 0.4
	environment.fog_density = 0.025
	world_environment.environment = environment
	add_child(world_environment)

	var light := DirectionalLight3D.new()
	light.name = "DirectionalLight3D"
	light.rotation = Vector3(-0.8, -0.5, 0)
	light.light_color = Color(0.65, 0.70, 0.80, 1)
	light.light_energy = 0.45
	light.shadow_enabled = true
	add_child(light)

func build_trench() -> void:
	make_box(self, "Floor", Vector3(6, 0.2, 14), Vector3(0, -0.1, 0), mud_material)
	make_box(self, "LeftWall", Vector3(0.3, 2.2, 14), Vector3(-3, 1.1, 0), mud_material)
	make_box(self, "RightWall", Vector3(0.3, 2.2, 14), Vector3(3, 1.1, 0), mud_material)
	make_box(self, "BackWall", Vector3(6, 2.2, 0.3), Vector3(0, 1.1, -7), mud_material)

	for i in range(3):
		make_box(self, "LeftPlank%d" % i, Vector3(0.12, 0.16, 10), Vector3(-2.70, 0.4 + i * 0.45, 0), wood_material)
		make_box(self, "RightPlank%d" % i, Vector3(0.12, 0.16, 10), Vector3(2.70, 0.4 + i * 0.45, 0), wood_material)

func build_props() -> void:
	make_crate("AmmoCrate1", Vector3(-1.4, 0.35, -1.0), Vector3(0, 0.2, 0))
	make_crate("AmmoCrate2", Vector3(1.3, 0.35, -3.0), Vector3(0, -0.3, 0))

	make_cylinder(self, "Log1", 0.18, 2.4, Vector3(1.8, 0.18, -4.8), wood_material, Vector3(PI / 2, 0, 0))
	make_cylinder(self, "Log2", 0.18, 2.4, Vector3(2.1, 0.18, -4.8), wood_material, Vector3(PI / 2, 0, 0))
	make_cylinder(self, "Log3", 0.18, 2.4, Vector3(1.95, 0.50, -4.8), wood_material, Vector3(PI / 2, 0, 0))

	make_box(self, "ClothLeft", Vector3(0.05, 1.2, 0.9), Vector3(-2.78, 1.25, -1.5), fabric_material)
	make_box(self, "ClothRight", Vector3(0.05, 1.0, 0.8), Vector3(2.78, 1.1, 1.5), fabric_material)

	make_helmet("HelmetGround", Vector3(1.6, 0.25, 0.5), Vector3.ZERO)
	make_helmet("HelmetWall", Vector3(-2.65, 1.65, -3.5), Vector3(0, 0, PI / 2))

	make_cigarette("CigaretteCrate", Vector3(-1.2, 0.75, -1.0), Vector3(0, 0, PI / 2))
	make_cigarette("CigaretteGround", Vector3(0.5, 0.04, 1.5), Vector3(0, 0, PI / 2))

func build_camera() -> void:
	var camera := Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0, 1.7, 6)
	camera.rotation = Vector3(-0.12, 0, 0)
	camera.fov = 70.0
	camera.current = true
	camera.set_script(load("res://scripts/player_controller.gd"))
	add_child(camera)

func make_box(parent: Node3D, node_name: String, box_size: Vector3, node_position: Vector3, material: Material, node_rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = box_size
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = node_position
	instance.rotation = node_rotation
	parent.add_child(instance)
	return instance

func make_cylinder(parent: Node3D, node_name: String, radius: float, height: float, node_position: Vector3, material: Material, node_rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = node_position
	instance.rotation = node_rotation
	parent.add_child(instance)
	return instance

func make_crate(node_name: String, node_position: Vector3, node_rotation: Vector3) -> void:
	var crate := Node3D.new()
	crate.name = node_name
	crate.position = node_position
	crate.rotation = node_rotation
	add_child(crate)
	make_box(crate, "Box", Vector3(1.2, 0.7, 0.8), Vector3.ZERO, wood_material)
	make_box(crate, "Lid", Vector3(1.24, 0.08, 0.84), Vector3(0, 0.39, 0), wood_material)
	make_box(crate, "StrapLeft", Vector3(0.06, 0.74, 0.82), Vector3(-0.35, 0, 0), metal_material)
	make_box(crate, "StrapRight", Vector3(0.06, 0.74, 0.82), Vector3(0.35, 0, 0), metal_material)

func make_helmet(node_name: String, node_position: Vector3, node_rotation: Vector3) -> void:
	var helmet := Node3D.new()
	helmet.name = node_name
	helmet.position = node_position
	helmet.rotation = node_rotation
	add_child(helmet)

	var dome_mesh := SphereMesh.new()
	dome_mesh.radius = 0.32
	dome_mesh.height = 0.64
	dome_mesh.radial_segments = 24
	dome_mesh.rings = 12
	var dome := MeshInstance3D.new()
	dome.name = "Dome"
	dome.mesh = dome_mesh
	dome.material_override = metal_material
	dome.scale = Vector3(1, 0.65, 1)
	helmet.add_child(dome)

	var brim_mesh := CylinderMesh.new()
	brim_mesh.top_radius = 0.40
	brim_mesh.bottom_radius = 0.40
	brim_mesh.height = 0.05
	brim_mesh.radial_segments = 24
	var brim := MeshInstance3D.new()
	brim.name = "Brim"
	brim.mesh = brim_mesh
	brim.material_override = metal_material
	brim.position = Vector3(0, -0.12, 0)
	helmet.add_child(brim)

func make_cigarette(node_name: String, node_position: Vector3, node_rotation: Vector3) -> void:
	var cigarette := Node3D.new()
	cigarette.name = node_name
	cigarette.position = node_position
	cigarette.rotation = node_rotation
	add_child(cigarette)
	make_cylinder(cigarette, "Paper", 0.03, 0.20, Vector3.ZERO, paper_material)
	make_cylinder(cigarette, "Filter", 0.035, 0.06, Vector3(0, 0.13, 0), filter_material)
