extends RefCounted

# Landmarks in the X/Z plane, in driving order. +Z is forward on the starting grid.
const LANDMARKS = [
	Vector2(3.5, 5), Vector2(3.5, 46), Vector2(3.5, 65),
	# Rettifilo: brake off the main straight, then change direction.
	Vector2(1, 72), Vector2(-6, 78), Vector2(-9, 85), Vector2(-9, 98),
	Vector2(-12, 112), Vector2(-22, 125), Vector2(-36, 136),
	# Second chicane at the entrance to the park.
	Vector2(-44, 141), Vector2(-47, 149), Vector2(-53, 154),
	# Two separate Lesmo-inspired rights, with room to unwind between them.
	Vector2(-70, 159), Vector2(-81, 158), Vector2(-88, 149),
	Vector2(-96, 130), Vector2(-97, 120), Vector2(-91, 109),
	Vector2(-71, 84), Vector2(-53, 59),
	# Ascari: left, right, left onto the back straight.
	Vector2(-45, 44), Vector2(-46, 34), Vector2(-42, 24),
	Vector2(-33, 13), Vector2(-31, 3), Vector2(-31, -39), Vector2(-31, -69),
	# Long final right sweeps back onto the start/finish straight.
	Vector2(-29, -83), Vector2(-22, -94), Vector2(-12, -96),
	Vector2(-3, -90), Vector2(2, -78), Vector2(3.5, -60), Vector2(3.5, -32)
]
const CENTER := Vector3(-47, 0, 31)
const ROAD_EDGE := 3.4
const WALL := 5.8

static func centerline() -> Curve2D:
	var curve := Curve2D.new()
	curve.bake_interval = 0.45
	for i in LANDMARKS.size():
		var p: Vector2 = LANDMARKS[i]
		var prev: Vector2 = LANDMARKS[posmod(i - 1, LANDMARKS.size())]
		var next: Vector2 = LANDMARKS[(i + 1) % LANDMARKS.size()]
		var tangent := (p.direction_to(next) + prev.direction_to(p)).normalized()
		curve.add_point(p, -tangent * p.distance_to(prev) / 3, tangent * p.distance_to(next) / 3)
	curve.add_point(curve.get_point_position(0), curve.get_point_in(0))
	return curve

static func build(race: Node3D) -> void:
	var curve := centerline()
	var grid: GridMap = race.get_node("GridMap")
	grid.clear()
	# Move the paddock vehicles off the layout to the start-line service area.
	for i in 3:
		var parked := race.get_node(["vehicle-truck-green", "vehicle-truck-purple", "vehicle-truck-red"][i]) as Node3D
		parked.position = Vector3(12, 0, 1 + i * 4)
	var plane: CollisionShape3D = race.get_node("Plane/CollisionShape3D")
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(180, 1, 310)
	plane.shape = floor_shape
	plane.position = CENTER + Vector3.DOWN * 0.5
	var ground := PlaneMesh.new()
	ground.size = Vector2(180, 310)
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color("#61ad88")
	ground.material = grass
	var field := MeshInstance3D.new()
	field.mesh = ground
	field.position = CENTER + Vector3.DOWN * 0.06
	race.add_child(field)

	var forest := grid.mesh_library.find_item_by_name("decoration-forest")
	var tents := grid.mesh_library.find_item_by_name("decoration-tents")
	for x in range(-16, 4, 2):
		for z in range(-15, 24, 2):
			var cell := Vector3i(x, 0, z)
			var world := grid.transform * grid.map_to_local(cell)
			var point := Vector2(world.x, world.z)
			var distance := point.distance_to(curve.get_closest_point(point))
			if distance > 12 and distance < 27:
				grid.set_cell_item(cell, tents if posmod(x + 3 * z, 13) == 0 else forest)

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wall_faces := PackedVector3Array()
	var steps := ceili(curve.get_baked_length() / 1.25)
	var centers := PackedVector3Array()
	var sides := PackedVector3Array()
	for i in steps:
		var p := curve.sample_baked(curve.get_baked_length() * i / steps)
		centers.append(Vector3(p.x, 0, p.y))
	for i in steps:
		var tangent := (centers[(i+1) % steps] - centers[posmod(i-1, steps)]).normalized()
		sides.append(Vector3(tangent.z, 0, -tangent.x))
	for i in steps:
		var j := (i + 1) % steps
		var a := centers[i]
		var b := centers[j]
		var u := sides[i]
		var v := sides[j]
		quad(surface, a-u*ROAD_EDGE, b-v*ROAD_EDGE, b+v*ROAD_EDGE, a+u*ROAD_EDGE, Color("#414755"))
		for side in [-1.0, 1.0]:
			var edge_a: Vector3 = a + u * ROAD_EDGE * side
			var edge_b: Vector3 = b + v * ROAD_EDGE * side
			var curb_a: Vector3 = edge_a + u * 0.38 * side
			var curb_b: Vector3 = edge_b + v * 0.38 * side
			var wall_a: Vector3 = a + u * WALL * side
			var wall_b: Vector3 = b + v * WALL * side
			quad(surface, edge_a, edge_b, curb_b, curb_a, Color.WHITE_SMOKE if i % 2 else Color("#d74943"))
			quad(surface, curb_a, curb_b, wall_b, wall_a, Color("#bbab86"))
			var top := Vector3.UP * 0.62
			quad(surface, wall_a, wall_b, wall_b+top, wall_a+top, Color("#bac8c8"))
			quad(surface, wall_a+top, wall_b+top, wall_b+top+v*0.16*side, wall_a+top+u*0.16*side, Color.WHITE_SMOKE)
			wall_faces.append_array([wall_a, wall_b, wall_b+top, wall_a, wall_b+top, wall_a+top])
	for col in 12:
		for row in 2:
			var x := 3.5 - ROAD_EDGE + col * ROAD_EDGE / 6
			var a := Vector3(x, 0.014, 8 + row * 0.5)
			var w := Vector3.RIGHT * ROAD_EDGE / 6
			var h := Vector3.BACK * 0.5
			quad(surface, a, a+h, a+w+h, a+w, Color.WHITE_SMOKE if (col+row)%2 else Color("#1a1c23"))
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.set_material(mat)
	var road := MeshInstance3D.new()
	road.name = "MonzaRoad"
	road.mesh = surface.commit()
	race.add_child(road)
	var barrier := ConcavePolygonShape3D.new()
	barrier.backface_collision = true
	barrier.set_faces(wall_faces)
	var collision := CollisionShape3D.new()
	collision.shape = barrier
	race.get_node("Plane").add_child(collision)

static func quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	var normal := (b-a).cross(c-a).normalized()
	if normal.y < 0:
		normal = -normal
	surface.set_normal(normal)
	surface.set_color(color)
	for vertex in [a, b, c, a, c, d]:
		surface.add_vertex(vertex)
