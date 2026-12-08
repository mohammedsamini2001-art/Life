extends Node3D

const ROAD_COLOR := Color("#343B42")
const SIDEWALK_COLOR := Color("#A9A39A")
const GROUND_COLOR := Color("#78866B")
const WINDOW_COLOR := Color("#253746")
const PLAYER_SCENE = preload("res://scenes/player/player.tscn")
const NPC_SCENE = preload("res://scenes/npc/first_resident.tscn")
const DELIVERY_SCENE = preload("res://scenes/items/hw001_delivery.tscn")

func _ready() -> void:
	_create_environment()
	_create_ground()
	_create_street()
	_create_buildings()
	_create_trees()
	_create_player()
	_create_npc()
	_create_delivery()
	_create_sun()

func _create_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()

	sky_material.sky_top_color = Color("#477BA4")
	sky_material.sky_horizon_color = Color("#B8C9CE")
	sky_material.ground_bottom_color = Color("#343B35")
	sky_material.ground_horizon_color = Color("#A4A18D")

	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#B9C8D4")
	environment.ambient_light_energy = 0.7

	world_environment.environment = environment
	add_child(world_environment)

func _create_ground() -> void:
	_add_box("District Ground", Vector3(120, 0.3, 100),
		Vector3(0, -0.3, 0), GROUND_COLOR)

	var ground_body := StaticBody3D.new()
	ground_body.name = "District Ground Collision"
	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(120, 0.3, 100)
	ground_collision.shape = ground_shape
	ground_body.position = Vector3(0, -0.17, 0)
	ground_body.add_child(ground_collision)
	add_child(ground_body)

func _create_street() -> void:
	_add_box("Main Road", Vector3(110, 0.12, 12),
		Vector3(0, -0.08, 0), ROAD_COLOR)

	_add_box("North Sidewalk", Vector3(110, 0.2, 3),
		Vector3(0, 0, -8), SIDEWALK_COLOR)

	_add_box("South Sidewalk", Vector3(110, 0.2, 3),
		Vector3(0, 0, 8), SIDEWALK_COLOR)

	for index in range(15):
		var x := -49.0 + float(index) * 7.0
		_add_box("Road Marking %02d" % index,
			Vector3(3, 0.025, 0.16),
			Vector3(x, 0.0, 0), Color("#E9DDAA"))

func _create_buildings() -> void:
	var colors := [
		Color("#C58E62"),
		Color("#D1B58D"),
		Color("#A96F54"),
		Color("#C5C0A4"),
		Color("#B58C70")
	]

	for index in range(8):
		var x := -42.0 + float(index) * 12.0
		var dimensions := Vector3(9, 7 + float(index % 3) * 2, 9)
		var color: Color = colors[index % colors.size()]

		_add_building("North Building %02d" % index,
			Vector3(x, 0, -18), dimensions, color, 1.0)

		_add_building("South Building %02d" % index,
			Vector3(x, 0, 18), dimensions, color.darkened(0.12), -1.0)

func _add_building(label: String, position: Vector3,
	dimensions: Vector3, wall_color: Color,
	facing: float) -> void:

	var center := position + Vector3(0, dimensions.y / 2.0, 0)
	_add_box(label, dimensions, center, wall_color)

	_add_box(label + " Roof",
		Vector3(dimensions.x + 0.5, 0.3, dimensions.z + 0.5),
		position + Vector3(0, dimensions.y + 0.15, 0),
		Color("#554C43"))

	for row in range(2):
		for column in range(2):
			var wx := position.x + (float(column) - 0.5) * 4.0
			var wy := 2.3 + float(row) * 2.0
			var wz := position.z + facing * (dimensions.z / 2.0 + 0.09)

			_add_box(label + " Window",
				Vector3(1.4, 1.1, 0.12),
				Vector3(wx, wy, wz), WINDOW_COLOR)

func _create_trees() -> void:
	for index in range(7):
		var x := -39.0 + float(index) * 13.0

		for side in [-1.0, 1.0]:
			var z: float = side * 11.0

			_add_cylinder("Tree Trunk",
				0.25, 2.5, Vector3(x, 1.25, z),
				Color("#765137"))

			_add_sphere("Tree Crown",
				1.5, Vector3(x, 3.2, z),
				Color("#426D43"))

func _create_spawn_marker() -> void:
	_add_cylinder("Player Spawn Marker",
		0.55, 1.8, Vector3(0, 0.9, 0),
		Color("#D8A54B"))

func _create_player() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody3D
	player.name = "MohammedSamini"
	player.position = Vector3(0, -0.02, 0)
	add_child(player)

func _create_npc() -> void:
	var resident := NPC_SCENE.instantiate() as Node3D
	resident.name = "FirstResident"
	resident.position = Vector3(0, -0.02, -5)
	add_child(resident)

func _create_delivery() -> void:
	var delivery := DELIVERY_SCENE.instantiate() as Node3D
	delivery.name = "DeliveryPackage"
	delivery.position = Vector3(5, 0, -12)
	add_child(delivery)

func _create_sun() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	add_child(sun)

func _add_box(label: String, dimensions: Vector3,
	position: Vector3, color: Color) -> void:

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions

	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0

	mesh_instance.name = label
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = position
	add_child(mesh_instance)

func _add_cylinder(label: String, radius: float,
	height: float, position: Vector3, color: Color) -> void:

	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height

	var material := StandardMaterial3D.new()
	material.albedo_color = color

	instance.name = label
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	add_child(instance)

func _add_sphere(label: String, radius: float,
	position: Vector3, color: Color) -> void:

	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0

	var material := StandardMaterial3D.new()
	material.albedo_color = color

	instance.name = label
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	add_child(instance)
