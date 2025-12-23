extends Node2D

var value: int = 0

@onready var label: Label = $Label

func _ready():
	update_label()

func add(points: int = 1):
	value += points
	update_label()

func reset():
	value = 0
	update_label()

func update_label():
	label.text = str(value)
