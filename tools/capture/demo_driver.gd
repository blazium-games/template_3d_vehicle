extends Node

# Scripted demo for docs/media. It plays the opener with fake input,
# prints one line per rule it checks, and shows a caption on screen.
# Run: blazium --path . res://tools/capture/capture.tscn
# DEMO_NO_CAPTIONS=1 hides the captions. DEMO_NO_HUD=1 also hides the HUD, for clean header frames.

const OPENER := "res://scenes/opener.tscn"

var opener: Node3D
var misses := 0
var clean := OS.get_environment("DEMO_NO_CAPTIONS") == "1"
var bare := OS.get_environment("DEMO_NO_HUD") == "1"

@onready var caption: Label = $Captions/Caption

func _ready() -> void:
	opener = load(OPENER).instantiate()
	get_tree().root.add_child.call_deferred(opener)
	await get_tree().process_frame
	get_tree().current_scene = opener
	caption.visible = not (clean or bare)
	opener.hud.visible = not bare
	await _pause(1.2)

	_say("Walk with WASD")
	var start: Vector3 = opener.walker.global_position
	await _hold("stride_east", 0.3)
	await _hold("stride_north", 0.5)
	_expect("walker moved", opener.walker.global_position.distance_to(start) > 1.0)

	_say("Space leaps")
	Input.action_press("leap")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("leap")
	await _pause(0.15)
	_expect("leap left the floor", not opener.walker.is_on_floor())
	await _pause(0.8)

	_say("F enters the car")
	await _tap_key(KEY_F)
	_expect("seated after F", opener.rules.seated)
	_expect("walker hidden in car", not opener.walker.visible)
	await _pause(0.8)

	_say("Rule: a second enter while seated is rejected")
	_expect("second enter rejected", opener.board() == false)
	await _pause(1.6)

	_say("F again steps out")
	await _tap_key(KEY_F)
	_expect("out of the car", not opener.rules.seated and opener.walker.visible)
	await _pause(0.8)
	_say("F enters again")
	await _tap_key(KEY_F)
	_expect("seated again", opener.rules.seated)
	await _pause(0.5)

	_say("Hold W to drive to the end of the road")
	var seat_z: float = opener.seat.position.z
	Input.action_press("stride_north")
	await _pause(1.5)
	_expect("car rolled forward", opener.seat.position.z < seat_z - 1.0)
	_expect("fuel spent per meter", opener.rules.fuel < 8.0 and opener.rules.fuel > 2.0)
	while get_tree().current_scene == opener:
		await get_tree().process_frame
	Input.action_release("stride_north")
	await get_tree().process_frame
	var follow := get_tree().current_scene
	_expect("stretch scene loaded", follow != null and follow.name == "Follow")
	_say("Six meters of road: on to scenes/stretch.tscn")
	await _pause(2.5)
	print("DEMO done misses=%d" % misses)
	get_tree().quit(misses)

func _say(text: String) -> void:
	caption.text = text
	print("DEMO say: ", text)

func _expect(label: String, ok: bool) -> void:
	if not ok:
		misses += 1
	print("DEMO %s: %s" % ["ok" if ok else "MISS", label])

func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _hold(action: String, seconds: float) -> void:
	Input.action_press(action)
	await _pause(seconds)
	Input.action_release(action)

func _tap_key(code: Key) -> void:
	var press := InputEventKey.new()
	press.physical_keycode = code
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().process_frame
	var lift := press.duplicate()
	lift.pressed = false
	Input.parse_input_event(lift)
	await get_tree().process_frame
