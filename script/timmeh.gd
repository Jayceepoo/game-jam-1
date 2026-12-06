extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 300.0

var last_direction: Vector2 = Vector2.RIGHT
var is_attacking: bool = false


func _physics_process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("attack") and not is_attacking:
		attack()
		
	if is_attacking:
		velocity = Vector2.ZERO  
		return
	
	process_movement()
	process_animation()
	move_and_slide()


#--------------------------------------------------------
# movement
#--------------------------------------------------------

func process_movement() -> void:

	var direction := Input.get_vector("left", "right", "up", "down")
	velocity = direction * SPEED

	
	if direction.x != 0:
		last_direction = Vector2(sign(direction.x), 0)
	elif direction.y != 0:
		last_direction = Vector2(0, sign(direction.y))


#--------------------------------------------------------
# animation
#--------------------------------------------------------

func process_animation() -> void:
	if is_attacking:
		return

	if velocity != Vector2.ZERO:
		play_animation("run", last_direction)
	else:
		play_animation("idle", last_direction)


func play_animation(prefix: String, dir: Vector2) -> void:
	if dir.x != 0:
		animated_sprite_2d.flip_h = dir.x < 0
		animated_sprite_2d.play(prefix + "_right")
	elif dir.y < 0:
		animated_sprite_2d.play(prefix + "_up")
	elif dir.y > 0:
		animated_sprite_2d.play(prefix + "_down")


#--------------------------------------------------------
# attacking
#--------------------------------------------------------

func attack() -> void:
	is_attacking = true
	play_animation("attack", last_direction)


func _on_animated_sprite_2d_animation_finished() -> void:
	if is_attacking:
		is_attacking = false
