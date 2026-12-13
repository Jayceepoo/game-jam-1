extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var swing_sword: AudioStreamPlayer2D = $"Swing Sword"
@onready var hitbox: Area2D = $Hitbox
@onready var health: HealthComponent = $Health

const SWORD_DAMAGE := 10
const INVINCIBLE_TIME := 0.8

var is_invincible := false


const SPEED = 300.0
const DASH_SPEED := 600.0
const DASH_DURATION := 0.2
const DASH_COOLDOWN := 1.0


var is_dashing := false
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0

var last_direction: Vector2 = Vector2.RIGHT
var is_attacking: bool = false
var hitbox_offset: Vector2

func _ready() -> void:
	hitbox_offset = hitbox.position
	health.died.connect(_on_died)

func _physics_process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("attack") and not is_attacking:
		attack()
		
	if is_attacking:
		velocity = Vector2.ZERO  
		return	
	if dash_cooldown_timer > 0.0:
			dash_cooldown_timer -= _delta

	process_movement(_delta)
	process_animation()
	move_and_slide()


#--------------------------------------------------------
# movement
#--------------------------------------------------------

func process_movement(delta: float) -> void:
	if is_dashing:
		dash_timer -= delta
		if dash_timer <= 0.0:
			is_dashing = false
		return
	var direction := Input.get_vector("left", "right", "up", "down",)
	
	if direction != Vector2.ZERO:
		velocity = direction * SPEED
		last_direction = direction
		update_hitbox_offset()
	else:
		velocity =Vector2.ZERO
		
	if Input.is_action_just_pressed("Dash") and dash_cooldown_timer <= 0:
		dash_cooldown_timer = DASH_COOLDOWN
		start_dash()
	
	
#----------------------------------------------
# DASH
#________________________

func start_dash() -> void:
	is_dashing = true
	dash_timer = DASH_DURATION
	dash_cooldown_timer = DASH_COOLDOWN
	velocity=last_direction.normalized()* DASH_SPEED
	await get_tree().create_timer(DASH_DURATION).timeout
	is_dashing = false
#--------------------------------------------------------
# animation
#--------------------------------------------------------

func process_animation() -> void:
	if is_attacking:
		return
		
	if is_dashing:
		play_animation("dash", last_direction)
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
	_deal_sword_damage()


func _deal_sword_damage() -> void:
	for body in hitbox.get_overlapping_bodies():
		var target := body.get_node_or_null("HealthComponent") as HealthComponent
		if target:
			target.take_damage(SWORD_DAMAGE)
	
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
	
#--------------------------------------------------------
# health
#--------------------------------------------------------

# Bosses and hazards call this on the player.
func take_damage(amount: int) -> void:
	if is_invincible:
		return
	health.take_damage(amount)
	if health.current_health > 0:
		_start_invincibility()


func _start_invincibility() -> void:
	is_invincible = true
	# flicker so the player can see they're protected
	var tween := create_tween().set_loops(4)
	tween.tween_property(animated_sprite_2d, "modulate:a", 0.3, 0.1)
	tween.tween_property(animated_sprite_2d, "modulate:a", 1.0, 0.1)
	await get_tree().create_timer(INVINCIBLE_TIME).timeout
	animated_sprite_2d.modulate.a = 1.0
	is_invincible = false


func _on_died() -> void:
	set_physics_process(false)
	# play a death animation, then reload / show game over:
	# get_tree().reload_current_scene()
