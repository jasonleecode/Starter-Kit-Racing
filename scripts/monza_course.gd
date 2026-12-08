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
const Road = preload("res://scripts/circuit_road.gd")

static func centerline() -> Curve2D:
	return Road.centerline(LANDMARKS)

static func build(race: Node3D) -> void:
	Road.build(race, centerline(), CENTER, Vector2(180, 310), "MonzaRoad", Rect2i(-16, -15, 20, 39))
