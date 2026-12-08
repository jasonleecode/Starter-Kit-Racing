extends RefCounted

const Road = preload("res://scripts/circuit_road.gd")
const CENTER := Vector3(-67, 0, -78)
# Simplified, rotated Shanghai centerline from bacinger/f1-circuits (see LICENSE).
# The slowest apexes are opened up to accommodate the game's road and barriers.
const LANDMARKS = [
	Vector2(3.5, 5), Vector2(3.5, 26),
	# T1–4: the tightening right spiral unwinds into a left.
	Vector2(1, 39), Vector2(-8, 50), Vector2(-21, 53), Vector2(-33, 49),
	Vector2(-39, 41), Vector2(-39, 34), Vector2(-35, 27), Vector2(-29, 25),
	Vector2(-18, 32), Vector2(-12, 31), Vector2(-9, 26), Vector2(-10, 20),
	Vector2(-17, 13), Vector2(-28, 9), Vector2(-39, 12),
	# T5–6: fast approach, then a tight right.
	Vector2(-96, 42), Vector2(-108, 45), Vector2(-152, 50),
	Vector2(-160, 49), Vector2(-164, 43), Vector2(-161, 37), Vector2(-141, 26),
	# T7–10: long loaded left and right, followed by a change of direction.
	Vector2(-94, 13), Vector2(-79, 6), Vector2(-70, -7), Vector2(-68, -18),
	Vector2(-73, -35), Vector2(-96, -55), Vector2(-103, -71),
	Vector2(-99, -84), Vector2(-90, -90), Vector2(-69, -95),
	Vector2(-63, -102), Vector2(-66, -111), Vector2(-76, -121), Vector2(-84, -121),
	# T11–13: left entry and an opening right feeding the back straight.
	Vector2(-175, -93), Vector2(-189, -88), Vector2(-192, -81),
	Vector2(-186, -73), Vector2(-185, -67), Vector2(-190, -62),
	Vector2(-202, -59), Vector2(-213, -63), Vector2(-221, -73),
	Vector2(-222, -83), Vector2(-216, -98), Vector2(-205, -107), Vector2(-191, -113),
	# T14–16: heavy braking, hairpin, then the final left onto the grid.
	Vector2(68, -207), Vector2(78, -210), Vector2(85, -207), Vector2(87, -201),
	Vector2(83, -194), Vector2(72, -189), Vector2(13, -165),
	Vector2(6, -160), Vector2(3.5, -149), Vector2(3.5, -52)
]

static func centerline() -> Curve2D:
	return Road.centerline(LANDMARKS)

static func build(race: Node3D) -> void:
	Road.build(race, centerline(), CENTER, Vector2(390, 340), "ShanghaiRoad", Rect2i(-33, -32, 48, 44))
	# Red seating tiers and repeated circular canopies along the main straight.
	var stand := Node3D.new()
	stand.position = Vector3(16, 0, -42)
	race.add_child(stand)
	for tier in 4:
		var seats := BoxMesh.new()
		seats.size = Vector3(1.6, 0.7 + tier * 0.6, 44)
		add_structure(stand, seats, Vector3(tier * 1.5, seats.size.y / 2, 0), Color("#b43b3e"))
	for bay in 5:
		var z := (bay - 2) * 8.5
		var mast := CylinderMesh.new()
		mast.top_radius = 0.22
		mast.bottom_radius = 0.32
		mast.height = 6
		add_structure(stand, mast, Vector3(4, 3, z), Color("#556475"))
		var roof := CylinderMesh.new()
		roof.bottom_radius = 4.3
		roof.top_radius = 3.9
		roof.height = 0.4
		add_structure(stand, roof, Vector3(3, 6, z), Color("#f0ead9"))

static func add_structure(parent: Node3D, mesh: PrimitiveMesh, pos: Vector3, color: Color) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material = material
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = pos
	parent.add_child(part)
