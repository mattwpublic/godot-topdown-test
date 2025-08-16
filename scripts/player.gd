extends CharacterBody2D
class_name Player

#TOP DOWNN PROJECT

signal died

@onready var camera_remote_transform = $CameraRemoteTransform2D
@onready var shoot_raycast = $ShootRaycast
@onready var shoot_sound = $ShootSound
@onready var laser_line = $LaserLine2D
@onready var anim_player = $AnimationPlayer

var speed = 300.0
var laser_on := false

func _ready() -> void:
	laser_line.visible = false

func _process(delta: float) -> void:
	look_at(get_global_mouse_position())
	
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
	
	if Input.is_action_just_pressed("toggle_laser"):
		laser_on = !laser_on
		laser_line.visible = laser_on
		if laser_line.visible:
			anim_player.play("turn_laser_on")
	
	if shoot_raycast.is_colliding():
		var point = shoot_raycast.get_collision_point()
		var local_point = to_local(point)
		laser_line.points[1] = local_point
	else:
		laser_line.points[1] = Vector2(1000, 5)

	if Input.is_action_just_pressed("shoot"):
		shoot_sound.play()
		if shoot_raycast.is_colliding():
			var collider = shoot_raycast.get_collider()
			if collider is Enemy:
				collider.player = self
				collider.take_damage(1)

func _physics_process(delta: float) -> void:
	var move_dir = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
	
	if move_dir != Vector2.ZERO:
		velocity = speed * move_dir.normalized()
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.y = move_toward(velocity.y, 0, speed)
		
	move_and_slide()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Enemy:
		died.emit()
		queue_free()
		print("toueched the player")
