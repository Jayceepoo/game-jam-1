class_name HealthComponent
extends Node
## Attach as a child of the Player and of the Boss. Holds health and emits signals the UI listens to.

signal health_changed(current: int, maximum: int)
signal max_health_changed(current: int, maximum: int)
signal died

@export var max_health: int = 6
var current_health: int


func _ready() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)


func take_damage(amount: int) -> void:
	if current_health <= 0:
		return
	current_health = max(current_health - amount, 0)
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		died.emit()


func heal(amount: int) -> void:
	current_health = min(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)


## Change max health (power-up, item, villager reward, etc.).
## heal_difference = true also gives the player the extra HP when max goes up.
func set_max_health(value: int, heal_difference: bool = false) -> void:
	var old_max := max_health
	max_health = max(value, 1)
	if not is_node_ready():
		return
	if heal_difference and max_health > old_max:
		current_health += max_health - old_max
	current_health = min(current_health, max_health)
	max_health_changed.emit(current_health, max_health)
	health_changed.emit(current_health, max_health)
