class_name ShotClock
extends Node
## Turn timer (FR-22, FR-23). Level calls start() when a turn begins and
## stop() when the shot is confirmed. If time runs out first it emits
## `expired`, and Level skips the turn.

signal expired
## Emitted when the whole seconds left change, so the HUD only redraws then.
signal ticked(seconds_left: int)

## How long each turn lasts, in seconds.
@export var turn_length := 20.0

var time_left := 0.0
var running := false
var _last_second := -1


func start() -> void:
	time_left = turn_length
	running = true
	_last_second = -1
	_emit_tick()


func stop() -> void:
	running = false


func seconds_left() -> int:
	return ceili(time_left)


func _process(delta: float) -> void:
	if not running:
		return
	time_left = maxf(time_left - delta, 0.0)
	_emit_tick()
	if time_left <= 0.0:
		running = false
		expired.emit()


func _emit_tick() -> void:
	var s := seconds_left()
	if s != _last_second:
		_last_second = s
		ticked.emit(s)
