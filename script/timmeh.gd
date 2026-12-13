extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var swing_sword: AudioStreamPlayer2D = $"Swing Sword"
@onready var hitbox: Area2D = $Hitbox


const SPEED = 300.0
const DASH_SPEED := 600.0
const DASH_DURATION := 0.2

var is_dashing := false
var last_direction: Vector2 = Vector2.RIGHT
var is_attacking: bool = false
var hitbox_offset: Vector2

func _ready() -> void:
	
	hitbox_offset = hitbox.position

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
	if is_dashing:
		return
	var direction := Input.get_vector("left", "right", "up", "down",)
	
	if direction != Vector2.ZERO:
		velocity = direction * SPEED
		last_direction = direction
		update_hitbox_offset()
	else:
		velocity =Vector2.ZERO
		
	if Input.is_action_just_pressed("Dash"):
		print ("Dash")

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
	swing_sword.play()
	play_animation("attack", last_direction)
	
func _on_animated_sprite_2d_animation_finished() -> void:
	if is_attacking:
		is_attacking = false

#----------------------------------------------
#Hitbox
#-----------------------------------------------
func update_hitbox_offset() -> void: 
	var x := hitbox_offset.x 
	var y := hitbox_offset.y 


	match last_direction:
		Vector2.LEFT:
			hitbox.position = Vector2(-x,y)
		Vector2.RIGHT:
			hitbox.position = Vector2(x,y)
		Vector2.UP:
			hitbox.position = Vector2(y,-x)
		Vector2.DOWN:
			hitbox.position = Vector2(-y,x)


func _on_cave_entrance_tree_entered() -> void:
	pass # Replace with function body.
