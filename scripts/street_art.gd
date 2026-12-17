extends Node3D

# Roadside dressing for the opener: KayKit City Builder road tiles,
# sidewalks, buildings, and streetlights, plus KayKit Forest trees and rocks.
# Pure decoration: RoadBed and Verge in opener.tscn do the collision.
# The drivable road runs from z = 2 to z = -14 and is 4 meters wide; one more
# tile sits behind the start. Tiles sit at y = -0.24 so the asphalt
# (0.07 in the tile, scaled 2x) meets RoadBed at -0.1.

const CITY_SCALE := 2.0
const ROAD := preload("res://assets/kaykit_city_builder/road_straight.gltf")
const FINISH := preload("res://assets/kaykit_city_builder/road_straight_crossing.gltf")
const WALK := preload("res://assets/kaykit_city_builder/base.gltf")
const LAMP := preload("res://assets/kaykit_city_builder/streetlight.gltf")
const BENCH := preload("res://assets/kaykit_city_builder/bench.gltf")
const HYDRANT := preload("res://assets/kaykit_city_builder/firehydrant.gltf")
const HOUSES: Array[PackedScene] = [
	preload("res://assets/kaykit_city_builder/building_A.gltf"),
	preload("res://assets/kaykit_city_builder/building_C.gltf"),
	preload("res://assets/kaykit_city_builder/building_B.gltf"),
]
const TREES: Array[PackedScene] = [
	preload("res://assets/kaykit_forest/Tree_1_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Tree_2_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Tree_4_A_Color1.gltf"),
]
const ROCK := preload("res://assets/kaykit_forest/Rock_1_A_Color1.gltf")
const BUSH := preload("res://assets/kaykit_forest/Bush_1_A_Color1.gltf")
# Road tile index 3 (z = -8) is the crossing: the car reaches it after six meters.
const FINISH_TILE := 3
const TILE_ZS: PackedFloat32Array = [4.0, 0.0, -4.0, -8.0, -12.0]

func _ready() -> void:
	_lay_road()
	_lay_blocks()
	_lay_greenery()

func _lay_road() -> void:
	for i in TILE_ZS.size():
		var tile := FINISH if i == FINISH_TILE else ROAD
		_put(tile, Vector3(0, -0.24, TILE_ZS[i]), 0.0, CITY_SCALE)
		_put(WALK, Vector3(-4, -0.24, TILE_ZS[i]), 0.0, CITY_SCALE)
		_put(WALK, Vector3(4, -0.24, TILE_ZS[i]), 0.0, CITY_SCALE)
	for z in [-1.0, -7.0, -13.0]:
		_put(LAMP, Vector3(-2.5, -0.1, z), PI, 2.6)
		_put(LAMP, Vector3(2.5, -0.1, z), 0.0, 2.6)
	_put(BENCH, Vector3(-4.6, -0.1, -3.0), PI * 0.5, 2.6)
	_put(HYDRANT, Vector3(3.0, -0.1, -4.4), 0.0, 2.6)

func _lay_blocks() -> void:
	for i in TILE_ZS.size():
		var z := TILE_ZS[i]
		_put(HOUSES[i % HOUSES.size()], Vector3(-8, -0.1, z), PI * 0.5, CITY_SCALE)
		_put(HOUSES[(i + 1) % HOUSES.size()], Vector3(8, -0.1, z), -PI * 0.5, CITY_SCALE)

func _lay_greenery() -> void:
	# A fixed seed keeps the roadside the same on every run.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 14:
		var side := -1.0 if i % 2 == 0 else 1.0
		var spot := Vector3(side * rng.randf_range(2.6, 13.0), -0.1, rng.randf_range(-30.0, -16.0))
		_put(TREES[i % TREES.size()], spot, rng.randf() * TAU, rng.randf_range(0.5, 0.75))
	for i in 8:
		var side := -1.0 if i % 2 == 0 else 1.0
		var spot := Vector3(side * rng.randf_range(11.0, 16.0), -0.1, rng.randf_range(-14.0, 4.0))
		_put(TREES[i % TREES.size()], spot, rng.randf() * TAU, rng.randf_range(0.55, 0.8))
	for i in 10:
		var side := -1.0 if i % 2 == 0 else 1.0
		var spot := Vector3(side * rng.randf_range(2.4, 9.0), -0.1, rng.randf_range(-16.0, -14.6))
		_put(ROCK if i % 3 == 0 else BUSH, spot, rng.randf() * TAU, rng.randf_range(1.2, 2.2))

func _put(scene: PackedScene, spot: Vector3, turn: float, size: float) -> Node3D:
	var piece: Node3D = scene.instantiate()
	piece.position = spot
	piece.rotation.y = turn
	piece.scale = Vector3.ONE * size
	add_child(piece)
	return piece
