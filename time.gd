extends Node2D

signal time_up
signal time_changed(time_left)

@export var start_time := 60

@onready var timer: Timer = $Timer
@onready var label: Label = $Label
@onready var pause_icon: Sprite2D = $PauseIcon

var time_left: int

func _ready():
	reset()
	pause_icon.hide()
	timer.timeout.connect(_on_timer_timeout)

func start():
	timer.start()

func stop():
	timer.stop()

func reset():
	time_left = start_time
	update_label()

func pause_for(seconds: float):
	timer.stop()
	label.hide()
	pause_icon.show()

	await get_tree().create_timer(seconds).timeout

	pause_icon.hide()
	label.show()
	timer.start()

func _on_timer_timeout():
	time_left -= 1
	emit_signal("time_changed", time_left)
	update_label()

	if time_left <= 0:
		timer.stop()
		emit_signal("time_up")

func update_label():
	label.text = str(time_left)

func show_timer():
	show()

func hide_timer():
	hide()
