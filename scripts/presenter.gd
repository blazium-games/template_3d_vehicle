extends Node3D

const Rules = preload("res://scripts/rules.gd")
const Hud = preload("res://scripts/hud.gd")
const FONT := preload("res://assets/font_m5x7/m5x7.ttf")
const DOOR_SOUND := preload("res://assets/pixelboy_ninja_adventure/impact.wav")
const LEAP_SOUND := preload("res://assets/pixelboy_ninja_adventure/jump.wav")
const ARRIVE_SOUND := preload("res://assets/pixelboy_ninja_adventure/success1.wav")
const REJECT_SOUND := preload("res://assets/obsydianx_interface_sfx/error_style_1_001.ogg")
const FUEL_SOUND := preload("res://assets/obsydianx_interface_sfx/cursor_style_2.ogg")
const ROAD_MUSIC := preload("res://assets/pixelboy_ninja_adventure/road.ogg")
const LEAP_SPEED := 5.0
const ROLL_SPEED := 2.0
const EYE_FOLLOW := 4.0
const FULL_TANK := 8.0
const ROAD_GOAL := 6.0
var rules = Rules.new()
# Meters rolled since the last drive_step. One step is one meter of road.
var rolled := 0.0
var _eye_offset := Vector3.ZERO
var _shake := 0.0
var _rims: Array[Node3D] = []
var _sounds := {}
var _dry_warned := false
var _arrived := false

@onready var walker: CharacterBody3D = $Walker
@onready var seat: MeshInstance3D = $Seat
@onready var walker_look: Node3D = $Walker/WalkerLook
@onready var car_art: Node3D = $Seat/CarArt
@onready var exhaust: CPUParticles3D = $Seat/Exhaust
@onready var rig_eye: Camera3D = $RigEye
@onready var hud: CanvasLayer = $Hud

func _ready() -> void:
	_paint_marks()
	_eye_offset = rig_eye.position - walker.position
	for node in car_art.find_children("*wheel*", "Node3D", true, false):
		_rims.append(node)
	_load_sounds()
	hud.notice("Walk to the taxi and press F to get in")

func _paint_marks() -> void:
	# Seeded centre-line paint: same seed, same road, every run.
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.98, 0.84, 0.25)
	var marks := rules.road_marks(3)
	var cursor := 0.0
	for mark in marks:
		var slab := MeshInstance3D.new()
		var box_mesh := BoxMesh.new()
		box_mesh.size = Vector3(0.26, 0.02, 1 + mark)
		slab.mesh = box_mesh
		slab.material_override = paint
		slab.position = Vector3(0, -0.085, cursor)
		add_child(slab)
		cursor -= 3.0

func _physics_process(_delta: float) -> void:
	hud.show_rules(rules.seated, rules.fuel, FULL_TANK, rules.travel, ROAD_GOAL)
	if rules.seated:
		_drive(_delta)
		return
	var wish := Vector2(
		Input.get_action_strength("stride_east") - Input.get_action_strength("stride_west"),
		Input.get_action_strength("stride_south") - Input.get_action_strength("stride_north")
	)
	walker.velocity.x = wish.x * 3.0
	walker.velocity.z = wish.y * 3.0
	if walker.is_on_floor():
		if Input.is_action_just_pressed("leap"):
			walker.velocity.y = LEAP_SPEED
			walker_look.hop()
			_sound("leap")
	else:
		walker.velocity.y -= 12.0 * _delta
	walker.move_and_slide()
	walker_look.pace(walker.velocity, walker.is_on_floor(), _delta)
	if walker.global_position.y < -4.0:
		walker.global_position = seat.global_position + Vector3(-1.2, 0.6, 0)
		walker.velocity = Vector3.ZERO
		hud.notice("Fell off the edge: back beside the taxi", Hud.BAD)

func _drive(delta: float) -> void:
	var throttle := Input.is_action_pressed("stride_north")
	if throttle:
		rolled += ROLL_SPEED * delta
	# Spend fuel per meter, not per frame, so the car visibly rolls.
	if rolled >= 1.0 and rules.drive_step(true):
		rolled -= 1.0
		_spent_fuel()
	var moving: bool = throttle and rules.fuel > 0.0
	if moving:
		seat.position.z -= ROLL_SPEED * delta
		for rim in _rims:
			rim.rotate_x(ROLL_SPEED * delta / 0.25)
	exhaust.emitting = moving
	if throttle and rules.fuel <= 0.0 and not _dry_warned:
		_dry_warned = true
		_sound("reject")
		hud.notice("Out of fuel: drive_step rejects motion", Hud.BAD)
	if rules.may_stretch() and not _arrived:
		_arrived = true
		set_physics_process(false)
		exhaust.emitting = false
		_sound("arrive")
		hud.notice("Six meters driven: end of the road", Hud.GOOD)
		# Never swap scenes inside a physics callback: fade first, then go.
		hud.fade_to(1.0, 0.6).tween_callback(_go.bind("res://scenes/stretch.tscn"))

func _process(delta: float) -> void:
	var target: Vector3 = seat.global_position if rules.seated else walker.global_position
	var want := target + _eye_offset
	rig_eye.position = rig_eye.position.lerp(want, minf(1.0, EYE_FOLLOW * delta))
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 1.5)
		rig_eye.h_offset = randf_range(-1.0, 1.0) * _shake * 0.3
		rig_eye.v_offset = randf_range(-1.0, 1.0) * _shake * 0.3
	else:
		rig_eye.h_offset = 0.0
		rig_eye.v_offset = 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("primary"):
		if rules.seated:
			step_out()
		else:
			board()

# Try to get in. A second enter while seated is rejected with a notice.
func board() -> bool:
	if not rules.try_enter():
		_sound("reject")
		_shake = 0.35
		_wobble(0.12)
		hud.notice("Rejected: already in the taxi", Hud.BAD)
		return false
	walker.global_position = seat.global_position + Vector3(0, 0.8, 0)
	walker.visible = false
	_sound("door")
	_shake = 0.2
	_wobble(0.06)
	hud.notice("In the taxi. Hold W to drive", Hud.GOOD)
	return true

func step_out() -> void:
	rules.leave_seat()
	# Step out beside the car, wherever it rolled to.
	walker.global_position = seat.global_position + Vector3(-1.2, 0.6, 0)
	walker.velocity = Vector3.ZERO
	walker.visible = true
	exhaust.emitting = false
	walker_look.wave()
	_sound("door")
	_wobble(0.04)
	hud.notice("Stepped out. F gets back in")

func _spent_fuel() -> void:
	_sound("fuel")
	hud.bump_gauge()
	var tag := Label3D.new()
	tag.text = "-1 fuel"
	tag.font = FONT
	tag.font_size = 64
	tag.outline_size = 12
	tag.modulate = Hud.ACCENT
	tag.outline_modulate = Hud.BASE
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.position = seat.position + Vector3(0, 1.4, 0)
	add_child(tag)
	var rise := create_tween()
	rise.set_parallel()
	rise.tween_property(tag, "position:y", tag.position.y + 1.0, 0.8)
	rise.tween_property(tag, "modulate:a", 0.0, 0.6).set_delay(0.2)
	rise.tween_property(tag, "outline_modulate:a", 0.0, 0.6).set_delay(0.2)
	rise.chain().tween_callback(tag.queue_free)

func _wobble(amount: float) -> void:
	# Squash the car on its springs, then let it settle.
	var squash := create_tween()
	squash.tween_property(car_art, "scale:y", car_art.scale.x * (1.0 - amount), 0.07)
	squash.tween_property(car_art, "scale:y", car_art.scale.x, 0.3).set_trans(Tween.TRANS_ELASTIC)

func _load_sounds() -> void:
	var table := {
		"door": [DOOR_SOUND, -8.0],
		"leap": [LEAP_SOUND, -12.0],
		"arrive": [ARRIVE_SOUND, -8.0],
		"reject": [REJECT_SOUND, -10.0],
		"fuel": [FUEL_SOUND, -14.0],
	}
	for key in table:
		var voice := AudioStreamPlayer.new()
		voice.stream = table[key][0]
		voice.volume_db = table[key][1]
		add_child(voice)
		_sounds[key] = voice
	var music := AudioStreamPlayer.new()
	var loop: AudioStreamOggVorbis = ROAD_MUSIC.duplicate()
	loop.loop = true
	music.stream = loop
	music.volume_db = -20.0
	add_child(music)
	music.play()

func _sound(key: String) -> void:
	_sounds[key].play()

func _go(next_path: String) -> void:
	get_tree().change_scene_to_file(next_path)
