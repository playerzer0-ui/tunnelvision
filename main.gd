extends Node2D

@onready var finite_timer = $FiniteTimer
@onready var menu_button = $MenuButton
@onready var circle: Area2D = $World/Circle
@onready var circle_sprite: Sprite2D = $World/Circle/Sprite2D
@onready var score = $World/Score
@onready var flashlight = $Flashlight
@onready var click_sound: AudioStreamPlayer2D = $ClickSound
@onready var flicker_sound: AudioStreamPlayer2D = $FlickerSound

var flickering := false
var game_active := false
var base_light_scale := Vector2.ONE

const PLUS_TEXTURE   = preload("res://images/plusCircle.png")
const PAUSE_TEXTURE  = preload("res://images/pauseCircle.png")
const NORMAL_TEXTURE = preload("res://images/circle.png")
const ELUSIVE_TEXTURE = preload("res://images/elusiveCircle.png")

func _ready():
	randomize()

	game_active = false

	menu_button.show_play()
	finite_timer.hide_timer()

	circle.set_process(false)
	circle.input_pickable = false
	circle.hide()
	base_light_scale = flashlight.scale


func _on_menu_pressed():
	click_sound.play()
	start_game()

func start_game():
	game_active = true
	stop_flashlight_flicker()

	circle.show()
	score.reset()
	finite_timer.reset()
	finite_timer.start()
	finite_timer.show_timer()

	menu_button.hide_button()

	circle.flashlight = flashlight
	circle.set_process(true)
	circle.input_pickable = true

	move_circle_randomly()

func _on_circle_clicked(_circle_node):
	if not game_active:
		return

	click_sound.play()
	match circle_sprite.texture:
		PLUS_TEXTURE:
			score.add(3)

		PAUSE_TEXTURE:
			finite_timer.pause_for(5.0)

		ELUSIVE_TEXTURE:
			brighten_flashlight()

		NORMAL_TEXTURE:
			score.add(1)  # normal circle

	circle.flee_speed = min(circle.flee_speed + 5, 220)
	change_circle_texture()
	move_circle_randomly()

func brighten_flashlight():
	flashlight.scale = base_light_scale * 4.0
	flashlight.color = Color(0.8, 0.8, 0, 1)
	
	await get_tree().create_timer(5.0).timeout
	flashlight.color = Color(1, 1, 1, 1)
	flashlight.scale = base_light_scale

func change_circle_texture():
	var roll := randf()  # 0.0 → 1.0

	if roll < 0.2:
		circle_sprite.texture = ELUSIVE_TEXTURE
	elif roll < 0.4:
		circle_sprite.texture = PAUSE_TEXTURE
	elif roll < 0.6:
		circle_sprite.texture = PLUS_TEXTURE
	else:
		circle_sprite.texture = NORMAL_TEXTURE

func move_circle_randomly():
	var viewport_size := get_viewport_rect().size
	var margin := 50

	circle.global_position = Vector2(
		randf_range(margin, viewport_size.x - margin),
		randf_range(margin, viewport_size.y - margin)
	)

func _on_time_up() -> void:
	game_active = false
	finite_timer.hide_timer()
	circle.hide()
	circle.set_process(false)
	menu_button.show_retry()

func _on_time_changed(time_left: int):
	if time_left <= 20 and time_left > 0 and not flickering:
		start_flashlight_flicker()

	if time_left <= 0 and flickering:
		stop_flashlight_flicker()

func start_flashlight_flicker():
	flickering = true
	flicker_sound.play()
	_flashlight_flicker_loop()

func stop_flashlight_flicker():
	flickering = false
	flicker_sound.stop()

	# restore flashlight
	flashlight.energy = 1.0
	flashlight.visible = true

func _flashlight_flicker_loop():
	while flickering:
		flashlight.energy = randf_range(0.3, 1.2)
		flashlight.visible = randf() > 0.1

		await get_tree().create_timer(randf_range(0.05, 0.15)).timeout
