extends RefCounted

const ROAD_EDGE := 3.4
const WALL := 5.8

static func centerline(landmarks: Array) -> Curve2D:
	var curve := Curve2D.new()
	curve.bake_interval = 0.45
	for i in landmarks.size():
		var p: Vector2 = landmarks[i]
		var prev: Vector2 = landmarks[posmod(i - 1, landmarks.size())]
		var next: Vector2 = landmarks[(i + 1) % landmarks.size()]
		var tangent := (p.direction_to(next) + prev.direction_to(p)).normalized()
		curve.add_point(p, -tangent * p.distance_to(prev) / 3, tangent * p.distance_to(next) / 3)
	curve.add_point(curve.get_point_position(0), curve.get_point_in(0))
	return curve

static func build(race: Node3D, curve: Curve2D, center: Vector3, field_size: Vector2, road_name: String, decoration_cells: Rect2i) -> void:
	var grid: GridMap = race.get_node("GridMap")
	grid.clear()
	# Move the paddock vehicles off the layout to the start-line service area.
	for i in 3:
		var parked := race.get_node(["vehicle-truck-green", "vehicle-truck-purple", "vehicle-truck-red"][i]) as Node3D
		parked.position = Vector3(12, 0, 1 + i * 4)
	var plane: CollisionShape3D = race.get_node("Plane/CollisionShape3D")
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(field_size.x, 1, field_size.y)
	plane.shape = floor_shape
	plane.position = center + Vector3.DOWN * 0.5
	var ground := PlaneMesh.new()
	ground.size = field_size
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color("#61ad88")
	ground.material = grass
	var field := MeshInstance3D.new()
	field.mesh = ground
	field.position = center + Vector3.DOWN * 0.06
	race.add_child(field)

	var forest := grid.mesh_library.find_item_by_name("decoration-forest")
	var tents := grid.mesh_library.find_item_by_name("decoration-tents")
	for x in range(decoration_cells.position.x, decoration_cells.end.x, 2):
		for z in range(decoration_cells.position.y, decoration_cells.end.y, 2):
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
	road.name = road_name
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
