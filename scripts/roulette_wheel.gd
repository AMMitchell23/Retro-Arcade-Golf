class_name RouletteWheel
extends Control
## The roulette wheel overlay (FR-18, FR-19, UC11).
## After the player confirms a shot, Level calls `spin()`. The wheel spins,
## lands on one modifier, shows it, and emits `spin_finished(modifier)`.
## Level then passes the launch velocity through `apply()`.
## Press SPACE or click while it spins to skip to the result.

signal spin_finished(modifier: Dictionary)

## Every slice of the wheel, in order around it. Each slice is equally likely.
## kind: what apply() does. value: how strong it is. good: helps (true),
## hurts (false), or neither (null), which sets the result's color.
const MODIFIERS: Array[Dictionary] = [
	{"name": "POWER BOOST", "kind": "scale", "value": 1.3, "good": true},
	{"name": "WEAK SWING", "kind": "scale", "value": 0.6, "good": false},
	{"name": "TAILWIND", "kind": "wind", "value": 300.0, "good": true},
	{"name": "HEADWIND", "kind": "wind", "value": -300.0, "good": false},
	{"name": "STEADY", "kind": "none", "value": 0.0, "good": null},
	{"name": "REVERSE", "kind": "reverse", "value": 0.0, "good": false},
	{"name": "MOON SHOT", "kind": "loft", "value": 25.0, "good": null},
	{"name": "WOBBLE", "kind": "wobble", "value": 15.0, "good": false},
]

const RADIUS := 170.0
const SPIN_TIME := 2.4      # seconds the wheel spins
const RESULT_TIME := 1.0    # seconds the result stays on screen
const MIN_TURNS := 4        # full turns before it lands
const MAX_SPEED := 2400.0   # cap on the modified launch speed
const GOOD_COLOR := Color("#39ff14")
const BAD_COLOR := Color("#ff3b3b")
const NEUTRAL_COLOR := Color("#ffe600")
const SLICE_COLORS: Array[Color] = [Color("#ff2bd6"), Color("#00e5ff")]

## Angle of the wheel in radians; slice 0 starts here.
var wheel_rotation := 0.0:
	set(value):
		wheel_rotation = value
		queue_redraw()

var modifier: Dictionary = {}
var _result := ""
var _result_color := Color.WHITE
var _spinning := false
var _tween: Tween


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## Spins the wheel and picks a modifier. Await `spin_finished` for the result.
func spin() -> void:
	modifier = _pick_modifier()
	_result = ""
	_spinning = true
	visible = true
	var index := MODIFIERS.find(_base_of(modifier))
	var target := _landing_rotation(index)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "wheel_rotation", target, SPIN_TIME) \
			.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(_show_result)
	_tween.tween_interval(RESULT_TIME)
	_tween.tween_callback(_finish)


## Returns `velocity` changed by the chosen modifier.
func apply(velocity: Vector2) -> Vector2:
	return apply_modifier(modifier, velocity)


static func apply_modifier(mod: Dictionary, velocity: Vector2) -> Vector2:
	var v := velocity
	var dir := signf(v.x) if v.x != 0.0 else 1.0
	match mod.get("kind", "none"):
		"scale":
			v *= float(mod["value"])
		"wind":
			# Pushes along (tailwind) or against (headwind) the shot's direction.
			v.x += dir * float(mod["value"])
		"reverse":
			v.x = -v.x
		"loft":
			# Tilts the shot toward straight up and adds a little speed.
			var up := deg_to_rad(float(mod["value"])) * dir
			v = v.rotated(-up) * 1.15
		"wobble":
			# A random tilt picked when the wheel landed.
			v = v.rotated(deg_to_rad(float(mod.get("tilt", 0.0))))
	return v.limit_length(MAX_SPEED)


## The result's color: green if it helps, red if it hurts, yellow if neither.
static func color_of(mod: Dictionary) -> Color:
	var good = mod.get("good")
	if good == null:
		return NEUTRAL_COLOR
	return GOOD_COLOR if good else BAD_COLOR


func _pick_modifier() -> Dictionary:
	var mod: Dictionary = MODIFIERS.pick_random().duplicate()
	if mod["kind"] == "wobble":
		var size: float = mod["value"]
		mod["tilt"] = randf_range(-size, size)
	return mod


func _base_of(mod: Dictionary) -> Dictionary:
	for m in MODIFIERS:
		if m["name"] == mod["name"]:
			return m
	return MODIFIERS[0]


## A rotation, a few turns ahead, that leaves slice `index` under the pointer.
func _landing_rotation(index: int) -> float:
	var slice := TAU / MODIFIERS.size()
	var jitter := randf_range(-0.35, 0.35) * slice
	var target := -PI / 2.0 - (index + 0.5) * slice + jitter
	var minimum := wheel_rotation + MIN_TURNS * TAU
	target += ceilf((minimum - target) / TAU) * TAU
	return target


func _show_result() -> void:
	_spinning = false
	_result = modifier["name"]
	_result_color = color_of(modifier)
	queue_redraw()


func _finish() -> void:
	visible = false
	spin_finished.emit(modifier)


func _unhandled_input(event: InputEvent) -> void:
	if not _spinning:
		return
	var skip := event.is_action_pressed("ui_accept")
	if event is InputEventMouseButton:
		skip = skip or (event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if skip:
		get_viewport().set_input_as_handled()
		_tween.custom_step(SPIN_TIME)


# --- Drawing ---------------------------------------------------------------

func _draw() -> void:
	var center := size / 2.0 + Vector2(0, -20)
	var font := ThemeDB.fallback_font
	var count := MODIFIERS.size()
	var slice := TAU / count

	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.05, 0.55))
	draw_circle(center, RADIUS + 14.0, Color(0.03, 0.03, 0.06, 0.95))

	for i in count:
		var a0 := wheel_rotation + i * slice
		var a1 := a0 + slice
		var neon := SLICE_COLORS[i % SLICE_COLORS.size()]
		var points := PackedVector2Array([center])
		for s in 17:
			points.append(center + Vector2.from_angle(lerpf(a0, a1, s / 16.0)) * RADIUS)
		draw_colored_polygon(points, Color(neon, 0.16))
		draw_line(center, center + Vector2.from_angle(a0) * RADIUS, neon, 2.0)

		# Label along the slice's middle, reading outward.
		var mid := a0 + slice / 2.0
		draw_set_transform(center, mid)
		var label: String = MODIFIERS[i]["name"]
		draw_string(font, Vector2(40, 6), label, HORIZONTAL_ALIGNMENT_LEFT, RADIUS - 48, 15,
				color_of(MODIFIERS[i]))
		draw_set_transform(Vector2.ZERO)

	# Glowing rim and hub.
	draw_arc(center, RADIUS, 0.0, TAU, 96, Color("#00e5ff", 0.25), 10.0)
	draw_arc(center, RADIUS, 0.0, TAU, 96, Color("#00e5ff"), 3.0)
	draw_circle(center, 16.0, Color(0.03, 0.03, 0.06))
	draw_arc(center, 16.0, 0.0, TAU, 32, Color("#ff2bd6"), 3.0)

	# Pointer at the top.
	var tip := center + Vector2(0, -RADIUS + 14.0)
	var pointer := PackedVector2Array([tip, tip + Vector2(-14, -34), tip + Vector2(14, -34)])
	draw_colored_polygon(pointer, Color("#ffe600"))

	var title := "== ROULETTE ==" if _result.is_empty() else _result
	var title_color := Color("#ff2bd6") if _result.is_empty() else _result_color
	var title_size := 26 if _result.is_empty() else 40
	draw_string(font, Vector2(0, center.y + RADIUS + 64), title, HORIZONTAL_ALIGNMENT_CENTER,
			size.x, title_size, title_color)
