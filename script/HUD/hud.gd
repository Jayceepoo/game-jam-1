extends CanvasLayer
## Root of your HUD scene (CanvasLayer). Assign the exports in the Inspector.

@export var player_health: HealthComponent
@export var boss_health: HealthComponent
@export var hearts: HeartsDisplay
@export var boss_bar: BossHealthBar


func _ready() -> void:
	hearts.connect_to(player_health)
##	boss_bar.connect_to(boss_health)

	# Changes stats whenever a power-up / item / villager reward changes something.
	States.modifiers_changed.connect(_apply_modifiers)
	_apply_modifiers()


func _apply_modifiers() -> void:
	player_health.set_max_health(States.get_player_max_health(), true)
## 	boss_health.set_max_health(States.get_boss_max_health())
