extends RigidBody3D

class_name Enemy

@export var move_dummy : bool = false
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var mesh_instance_3d_2: MeshInstance3D = $MeshInstance3D2

var dummy_color : StandardMaterial3D = preload("res://Materials/test_dummy_material.tres")
var dummy_hurt_color : StandardMaterial3D = preload("res://Materials/test_dummy_hurt_flash.tres")

func _ready() -> void:
	if move_dummy:
		animation_player.play("side_to_side")
	SignalBus.gun_shot.connect(_detect_bullet)

func _detect_bullet(target: Enemy) -> void:
	if target == self:
		var hurt_flash := get_tree().create_tween()
		hurt_flash.tween_property(mesh_instance_3d_2, "material_overlay", dummy_hurt_color, 0.1)
		hurt_flash.tween_property(mesh_instance_3d_2, "material_overlay", dummy_color, 0.1)
		SoundBus.ouch.play()
