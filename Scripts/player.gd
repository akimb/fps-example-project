extends CharacterBody3D
class_name Player

@export var camera : Camera3D = null
@export var mouse_sensitivity := 0.0015
@export var move_speed := 5.0
@export var jump_speed := 8.0
@export var sprint_factor := 2.0
@export var slowmo_time := 5.0
@export var equipped_gun : Gun = null

@onready var screen_color_effect: ColorRect = $Camera3D/UI/ScreenColorEffect
@onready var slowdown_timer: Timer = $"Slowdown Timer"


var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var screen_size : Vector2 = Vector2.ZERO
var screen_center : Vector2 = Vector2.ZERO
var is_slowmo : bool = false
var slowdown_hum_speed_up : bool = false
	
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	SignalBus.gun_equipped.emit(equipped_gun)
	#equipped_gun.gun_cast.reparent(camera)
	#equipped_gun.gun_cast.transform = Transform3D.IDENTITY
	#equipped_gun.gun_cast.target_position = Vector3(0, 0, -150)
	
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		GameManager.toggle_pause_menu()

func _physics_process(delta: float) -> void:
	basic_movement(delta)
	aim_gun()
	move_and_slide()


func basic_movement(delta: float) -> void:
	velocity.y += -gravity * delta
	var input = Input.get_vector("left", "right", "forward", "backward")
	var movement_dir = transform.basis * Vector3(input.x, 0, input.y)
	if Input.is_action_pressed("sprint"):
		velocity.x = sprint_factor * movement_dir.x * move_speed
		velocity.z = sprint_factor * movement_dir.z * move_speed
	else:
		velocity.x = movement_dir.x * move_speed
		velocity.z = movement_dir.z * move_speed
	
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = jump_speed

## TODO Set up coyote time

func aim_gun() -> void:
	if equipped_gun:
		if Input.is_action_pressed("aim"):
			var aiming := get_tree().create_tween()
			aiming.tween_property(equipped_gun, "position", Vector3(0.026, -0.368, -0.77), 0.2)
		else:
			var return_gun := get_tree().create_tween()
			return_gun.tween_property(equipped_gun, "position", Vector3(0.633, -0.583, -0.875), 0.2)
	else:
		return

func _input(event) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, -deg_to_rad(70), deg_to_rad(70))
	
	if Input.is_action_just_pressed("slowdown") and not is_slowmo:
		is_slowmo = true
		SoundBus.slowmo_begin.play()
		SoundBus.slowdown_hum.play()
		slowdown_timer.start()
		#var slowdown_timer = get_tree().create_timer(slowmo_time, true, false, true)
		var screen_slow_effect = get_tree().create_tween()
		screen_slow_effect.tween_property(screen_color_effect, "color", Color(0.282, 0.0, 0.0, 0.392), 0.1)
		Engine.time_scale = 0.25

func _on_slowdown_timer_timeout() -> void:
	var screen_normal = get_tree().create_tween()
	screen_normal.tween_property(screen_color_effect, "color", Color(0.0, 0.0, 0.0, 0.0), 0.1)
	SoundBus.slowmo_begin.stop()
	SoundBus.slowdown_hum.stop()
	SoundBus.slowmo_end.play()
	Engine.time_scale = 1.0
	is_slowmo = false
