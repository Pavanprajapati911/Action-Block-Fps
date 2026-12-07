extends Node3D
class_name InteractDoor

## Smooth swinging doorway that opens automatically when the player approaches
## (or can be toggled with E). Hinged on its left edge.

const SFX_DOOR: AudioStream = preload("res://resources/audio/door_open.wav")

@export var open_angle_deg: float = -98.0
@export var open_speed: float = 5.5
@export var auto_open_on_approach: bool = true

@onready var hinge: Node3D = $Hinge
@onready var trigger_area: Area3D = $TriggerArea

var _is_open: bool = false
var _player_nearby: bool = false
var _target_angle: float = 0.0
var _door_audio: AudioStreamPlayer3D

func _ready() -> void:
	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.body_exited.connect(_on_body_exited)
	_door_audio = AudioStreamPlayer3D.new()
	_door_audio.stream = SFX_DOOR
	_door_audio.volume_db = -3.0
	_door_audio.max_distance = 22.0
	add_child(_door_audio)

func _process(delta: float) -> void:
	if hinge:
		hinge.rotation.y = lerpf(hinge.rotation.y, _target_angle, minf(1.0, delta * open_speed))

func _unhandled_input(event: InputEvent) -> void:
	if _player_nearby and event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo and k.keycode == KEY_E:
			toggle_open()
			get_viewport().set_input_as_handled()

func open_door() -> void:
	if not _is_open and _door_audio:
		_door_audio.pitch_scale = randf_range(0.95, 1.05)
		_door_audio.play()
	_is_open = true
	_target_angle = deg_to_rad(open_angle_deg)

func close_door() -> void:
	if _is_open and _door_audio:
		_door_audio.pitch_scale = randf_range(0.88, 0.96)
		_door_audio.play()
	_is_open = false
	_target_angle = 0.0

func toggle_open() -> void:
	if _is_open:
		close_door()
	else:
		open_door()

func _on_body_entered(body: Node3D) -> void:
	if body is ActionPlayer or body.collision_layer & 2:
		_player_nearby = true
		if auto_open_on_approach:
			open_door()

func _on_body_exited(body: Node3D) -> void:
	if body is ActionPlayer or body.collision_layer & 2:
		_player_nearby = false
