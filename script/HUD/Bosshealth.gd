class_name BossHealthBar
extends ProgressBar

@export var boss_name: String = "Boss"
@export var pixels_per_hp: float = 0.0
@export var fill_time: float = 0.25

var _tween: Tween


func _ready() -> void:
	show_percentage = false
	var label := get_node_or_null("NameLabel") as Label
	if label:
		label.text = boss_name


func connect_to(health: HealthComponent) -> void:
	health.health_changed.connect(_on_health_changed)
	health.max_health_changed.connect(_on_max_changed)
	_on_max_changed(health.current_health, health.max_health)
	value = health.current_health


func _on_max_changed(_current: int, maximum: int) -> void:
	max_value = maximum
	if pixels_per_hp > 0.0:
		custom_minimum_size.x = maximum * pixels_per_hp


func _on_health_changed(current: int, maximum: int) -> void:
	max_value = maximum
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "value", current, fill_time)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
