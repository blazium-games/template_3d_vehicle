extends Node3D

# The walker's look: a KayKit rogue on the shared Rig_Medium clips.
# The capsule body in opener.tscn still does the physics; this node only
# turns to face the stride and picks idle, walk, or jump clips.

const FIGURE := preload("res://assets/kaykit_adventurers/rogue.glb")
const CLIP_SOURCES: Array[PackedScene] = [
	preload("res://assets/kaykit_adventurers/rig_medium_general.glb"),
	preload("res://assets/kaykit_adventurers/rig_medium_movement_basic.glb"),
]
const LOOPED: PackedStringArray = ["Idle_A", "Walking_A", "Jump_Idle"]
const FIGURE_SCALE := 0.56
const TURN_RATE := 12.0

var _figure: Node3D
var _clip_player: AnimationPlayer

func _ready() -> void:
	_figure = FIGURE.instantiate()
	_figure.scale = Vector3.ONE * FIGURE_SCALE
	add_child(_figure)
	_clip_player = AnimationPlayer.new()
	_figure.add_child(_clip_player)
	_clip_player.add_animation_library("", _clips())
	_clip_player.animation_finished.connect(_on_clip_done)
	_clip_player.play("Idle_A")

# Called every physics frame with the walker's velocity.
func pace(velocity: Vector3, grounded: bool, delta: float) -> void:
	var flat := Vector2(velocity.x, velocity.z)
	if flat.length() > 0.1:
		var want := atan2(flat.x, flat.y)
		_figure.rotation.y = lerp_angle(_figure.rotation.y, want, minf(1.0, TURN_RATE * delta))
	var clip := "Idle_A"
	if not grounded:
		clip = "Jump_Idle"
	elif flat.length() > 0.1:
		clip = "Walking_A"
	if _clip_player.current_animation != clip and _clip_player.current_animation != "Jump_Start":
		_clip_player.play(clip, 0.12, 1.3 if clip == "Walking_A" else 1.0)

func hop() -> void:
	_clip_player.play("Jump_Start", 0.05, 1.6)

func wave() -> void:
	_clip_player.play("Interact", 0.1, 1.4)

func _on_clip_done(clip: StringName) -> void:
	if not LOOPED.has(clip):
		_clip_player.play("Idle_A", 0.15)

func _clips() -> AnimationLibrary:
	var library := AnimationLibrary.new()
	for source in CLIP_SOURCES:
		var rig: Node = source.instantiate()
		var source_player: AnimationPlayer = rig.find_child("AnimationPlayer", true, false)
		for clip in source_player.get_animation_list():
			if library.has_animation(clip):
				continue
			var copy: Animation = source_player.get_animation(clip).duplicate()
			if LOOPED.has(clip):
				copy.loop_mode = Animation.LOOP_LINEAR
			library.add_animation(clip, copy)
		rig.free()
	return library
