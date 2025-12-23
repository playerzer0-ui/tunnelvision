extends Area2D

signal clicked(circle)

@export var flee_speed := 120.0        # pixels/sec (slow enough to be fair)
@export var flee_distance := 250.0     # only flee if flashlight is close

var flashlight: Node2D = null

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		emit_signal("clicked", self)

func _process(delta):
	if flashlight == null:
		return

	var to_light = global_position - flashlight.global_position
	var distance = to_light.length()

	if distance < flee_distance:
		# Move away smoothly
		var direction = to_light.normalized()
		global_position += direction * flee_speed * delta

func _physics_process(_delta):
	var viewport_size = get_viewport_rect().size
	var margin := 40

	global_position.x = clamp(global_position.x, margin, viewport_size.x - margin)
	global_position.y = clamp(global_position.y, margin, viewport_size.y - margin)
