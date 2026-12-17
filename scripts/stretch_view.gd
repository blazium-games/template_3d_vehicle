extends Node3D

# The follow-on scene: the taxi parked at the end of the road.
# This is where the next rule goes (see docs/engineer.md: a fuel stop).

const Hud = preload("res://scripts/hud.gd")
const LOT := preload("res://assets/kaykit_city_builder/base.gltf")
const HOUSE := preload("res://assets/kaykit_city_builder/building_C.gltf")
const LAMP := preload("res://assets/kaykit_city_builder/streetlight.gltf")
const TREES: Array[PackedScene] = [
	preload("res://assets/kaykit_forest/Tree_1_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Tree_2_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Tree_4_A_Color1.gltf"),
]

func _ready() -> void:
	for x in [-2.0, 2.0]:
		for z in [0.0, 4.0]:
			_put(LOT, Vector3(x, -0.19, z), 0.0, 2.0)
	_put(HOUSE, Vector3(-2, 0.0, -4), 0.0, 2.0)
	_put(HOUSE, Vector3(2, 0.0, -4), PI, 2.0)
	_put(LAMP, Vector3(3.6, 0.01, 2.0), 0.0, 2.6)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 9:
		var spot := Vector3(rng.randf_range(-9.0, 9.0), 0.0, rng.randf_range(-12.0, -6.0))
		_put(TREES[i % TREES.size()], spot, rng.randf() * TAU, rng.randf_range(0.5, 0.75))
	_build_banner()

func _build_banner() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var fade := ColorRect.new()
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.color = Color.BLACK
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _plate())
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.offset_top = 28
	layer.add_child(panel)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", -4)
	panel.add_child(lines)
	lines.add_child(_line("End of the road", Color.WHITE, 72))
	lines.add_child(_line("Six meters on the taxi's fuel. Add the next rule here.", Hud.SOFT, 32))
	lines.add_child(_line("Made with Blazium", Hud.ACCENT, 32))
	layer.add_child(fade)
	create_tween().tween_property(fade, "color:a", 0.0, 0.6)

func _line(text: String, tint: Color, size: int) -> Label:
	var line := Label.new()
	line.text = text
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_theme_font_override("font", Hud.FONT)
	line.add_theme_font_size_override("font_size", size)
	line.add_theme_color_override("font_color", tint)
	return line

func _plate() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(Hud.BASE, 0.9)
	style.border_color = Hud.ACCENT
	style.border_width_left = 6
	style.set_corner_radius_all(4)
	style.content_margin_left = 28
	style.content_margin_right = 24
	style.content_margin_top = 4
	style.content_margin_bottom = 12
	return style

func _put(scene: PackedScene, spot: Vector3, turn: float, size: float) -> void:
	var piece: Node3D = scene.instantiate()
	piece.position = spot
	piece.rotation.y = turn
	piece.scale = Vector3.ONE * size
	add_child(piece)
