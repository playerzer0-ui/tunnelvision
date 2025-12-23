extends Node2D

signal pressed

@onready var button: TextureButton = $TextureButton

const PLAY_TEXTURE  = preload("res://images/play.png")
const RETRY_TEXTURE = preload("res://images/retry.png")

func _ready():
	button.pressed.connect(_on_pressed)
	show_play()

func show_play():
	button.texture_normal = PLAY_TEXTURE
	show()

func show_retry():
	button.texture_normal = RETRY_TEXTURE
	show()

func hide_button():
	hide()

func _on_pressed():
	emit_signal("pressed")
