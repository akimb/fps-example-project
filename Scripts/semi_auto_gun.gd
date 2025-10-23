extends Node3D

class_name Gun

@export var gun_model : Node3D = null
@export var recoil_position_offset : Vector3 = Vector3(0.0, 0.0, 0.15)
#@export var recoil_rotation_offset : Vector3 = Vector3(5.0, 0.0, 0.0)
@export var player_cam_offset : Vector3 = Vector3(5.0, 0.0, 0.0)
@export var muzzle_flash : Node3D = null

@onready var gun_cast: RayCast3D = $"Gun Cast"

var is_equipped : bool = false
var activate_gun : bool = false
var original_pos : Vector3 = Vector3.ZERO
var original_rot : Vector3 = Vector3.ZERO
var player_cam : Camera3D = null
var player_cam_original_rot : Vector3 = Vector3.ZERO
var can_shoot : bool = false

func _ready() -> void:
	SignalBus.gun_equipped.connect(_on_equipped)
	original_pos = gun_model.position
	#original_rot = gun_model.rotation_degrees
	player_cam = get_viewport().get_camera_3d()
	player_cam_original_rot = player_cam.rotation

func _physics_process(_delta: float) -> void:
	if activate_gun:
		shoot()

func shoot() -> void:
	if Input.is_action_just_pressed("shoot"):
		SoundBus.pistol_shot.play()
		play_shoot_anim()
		_enable_raycast(0.1)
		var target := gun_cast.get_collider()
		if target is Enemy:
			SignalBus.gun_shot.emit(target)

func _on_equipped(gun: Gun) -> void:
	if gun == self:
		print("ACTIVE GUN: ", gun)
		activate_gun = true
	else:
		activate_gun = false

func play_shoot_anim() -> void:
	var shoot_anim := get_tree().create_tween()
	shoot_anim.tween_property(muzzle_flash, "visible", true, 0.05)
	shoot_anim.tween_property(muzzle_flash, "visible", false, 0.05)
	shoot_anim.tween_property(muzzle_flash, "rotation", Vector3(0.0, 0.0, randf_range(0, 2*PI)), 0.05)
	shoot_anim.tween_property(gun_model, "position", original_pos + recoil_position_offset, 0.05)
	shoot_anim.tween_property(gun_model, "position", original_pos, 0.05)
	var target_rot_x = clampf(
		player_cam.rotation.x + deg_to_rad(player_cam_offset.x),
		-deg_to_rad(70),
		deg_to_rad(70)
	)
	shoot_anim.tween_property(player_cam, "rotation:x", target_rot_x, 0.05)
	#shoot_anim.tween_property(player_cam, "rotation:x", player_cam_original_rot.x, 0.1)

func _enable_raycast(duration: float) -> void:
	gun_cast.enabled = true
	await get_tree().create_timer(duration).timeout
	gun_cast.enabled = false
