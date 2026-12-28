extends CanvasLayer

# Heads-up display: state panel with a fuel gauge and road meter, a notice
# line for every rule, the pause veil, and a fade for the trip to the stretch.
# Colours follow the Blazium Hub. Every control ignores the mouse, so a left
# click still reaches "primary".

const FONT := preload("res://assets/font_m5x7/m5x7.ttf")
const BASE := Color("#231C37")
const ACCENT := Color("#AD41DE")
const GOOD := Color("#7CE38B")
const BAD := Color("#FF7A7A")
const SOFT := Color(0.85, 0.82, 0.95)
const FUEL_LOW := Color("#FFB347")
const CELL_OFF := Color(1, 1, 1, 0.12)

var _state: Label
var _road: Label
var _cells: Array[ColorRect] = []
var _gauge: HBoxContainer
var _notice: Label
var _notice_box: PanelContainer
var _notice_fade: Tween
var _veil: ColorRect
var _fade: ColorRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root: Control = _full_rect(Control.new())
	var look := Theme.new()
	look.default_font = FONT
	look.default_font_size = 32
	root.theme = look
	add_child(root)
	_build_panel(root)
	_build_notice(root)
	_build_corners(root)
	_build_veil(root)
	_fade = _full_rect(ColorRect.new())
	_fade.color = Color(0, 0, 0, 0)
	root.add_child(_fade)

func _process(_delta: float) -> void:
	var guard: Node = get_node_or_null("/root/BootGuard")
	_veil.visible = guard != null and guard.halted

# Called by the presenter whenever the rules change.
func show_rules(seated: bool, fuel: float, full: float, travel: float, goal: float) -> void:
	_state.text = "in the car" if seated else "on foot"
	_state.add_theme_color_override("font_color", GOOD if seated else SOFT)
	_road.text = "road %d / %d m" % [int(travel), int(goal)]
	var lit := int(ceil(fuel))
	var tint := FUEL_LOW if fuel <= full * 0.25 else ACCENT
	for i in _cells.size():
		_cells[i].color = tint if i < lit else CELL_OFF

func bump_gauge() -> void:
	_gauge.pivot_offset = _gauge.size * 0.5
	var pop := create_tween()
	pop.tween_property(_gauge, "scale", Vector2(1.12, 1.12), 0.06)
	pop.tween_property(_gauge, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK)

func notice(text: String, tint: Color = SOFT) -> void:
	_notice.text = text
	_notice.add_theme_color_override("font_color", tint)
	_notice_box.pivot_offset = _notice_box.size * 0.5
	if _notice_fade != null:
		_notice_fade.kill()
	_notice_box.modulate = Color.WHITE
	_notice_box.scale = Vector2(1.08, 1.08)
	_notice_fade = create_tween()
	_notice_fade.tween_property(_notice_box, "scale", Vector2.ONE, 0.15)
	_notice_fade.tween_interval(2.4)
	_notice_fade.tween_property(_notice_box, "modulate:a", 0.0, 0.5)

func fade_to(alpha: float, time: float) -> Tween:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", alpha, time)
	return tween

func _build_panel(root: Control) -> void:
	var panel: PanelContainer = _boxed(PanelContainer.new())
	panel.position = Vector2(16, 16)
	root.add_child(panel)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", -4)
	panel.add_child(lines)
	lines.add_child(_label("VEHICLE 3D", ACCENT))
	_state = _label("on foot", SOFT)
	lines.add_child(_state)
	_gauge = HBoxContainer.new()
	_gauge.add_theme_constant_override("separation", 4)
	_gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_child(_gauge)
	_gauge.add_child(_label("fuel ", SOFT))
	for i in 8:
		var cell := ColorRect.new()
		cell.custom_minimum_size = Vector2(14, 20)
		cell.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_gauge.add_child(cell)
		_cells.append(cell)
	_road = _label("", SOFT)
	lines.add_child(_road)

func _build_notice(root: Control) -> void:
	_notice_box = _boxed(PanelContainer.new())
	_notice_box.anchor_left = 0.5
	_notice_box.anchor_right = 0.5
	_notice_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_notice_box.offset_top = 18
	_notice_box.modulate.a = 0.0
	root.add_child(_notice_box)
	_notice = _label("", SOFT)
	_notice_box.add_child(_notice)

func _build_corners(root: Control) -> void:
	var hint: Label = _label("WASD walk   Space leap   F enter / exit   W drive   Esc pause", SOFT)
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = 18
	hint.offset_top = -40
	hint.add_theme_color_override("font_outline_color", BASE)
	hint.add_theme_constant_override("outline_size", 6)
	root.add_child(hint)
	var made: Label = _label("Made with Blazium", ACCENT)
	made.anchor_left = 1.0
	made.anchor_right = 1.0
	made.anchor_top = 1.0
	made.anchor_bottom = 1.0
	made.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	made.offset_right = -18
	made.offset_top = -40
	made.add_theme_color_override("font_outline_color", BASE)
	made.add_theme_constant_override("outline_size", 6)
	root.add_child(made)

func _build_veil(root: Control) -> void:
	_veil = _full_rect(ColorRect.new())
	_veil.color = Color(BASE, 0.8)
	_veil.visible = false
	root.add_child(_veil)
	var lines: VBoxContainer = _full_rect(VBoxContainer.new())
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	_veil.add_child(lines)
	var title: Label = _label("Paused", Color.WHITE)
	title.add_theme_font_size_override("font_size", 96)
	lines.add_child(title)
	lines.add_child(_label("Esc to resume", SOFT))
	lines.add_child(_label("Made with Blazium", ACCENT))
	for line in lines.get_children():
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _boxed(box: PanelContainer) -> PanelContainer:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(BASE, 0.88)
	style.border_color = ACCENT
	style.border_width_left = 6
	style.set_corner_radius_all(4)
	style.content_margin_left = 18
	style.content_margin_right = 16
	style.content_margin_top = 6
	style.content_margin_bottom = 10
	box.add_theme_stylebox_override("panel", style)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box

func _label(text: String, tint: Color) -> Label:
	var line := Label.new()
	line.text = text
	line.add_theme_color_override("font_color", tint)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line

func _full_rect(control: Control) -> Control:
	control.set_anchors_preset(Control.PRESET_FULL_RECT)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return control
