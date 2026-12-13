class_name HeartsDisplay
extends HBoxContainer

@export var full_heart: Texture2D
@export var half_heart: Texture2D
@export var empty_heart: Texture2D
@export var heart_size: Vector2 = Vector2(32, 32)
@export var hp_per_heart: int = 2

var _hearts: Array[TextureRect] = []
var _max_health: int = 0
var _health: int = 0


func connect_to(health: HealthComponent) -> void:
	health.health_changed.connect(update_hearts)
	update_hearts(health.current_health, health.max_health)


func update_hearts(current: int, maximum: int) -> void:
	if maximum != _max_health:
		_rebuild(maximum)

	var previous := _health
	_health = current

	for i in _hearts.size():
		var heart_hp := clampi(current - i * hp_per_heart, 0, hp_per_heart)
		var tex: Texture2D = empty_heart
		if heart_hp >= hp_per_heart:
			tex = full_heart
		elif heart_hp > 0:
			tex = half_heart
		_hearts[i].texture = tex

	if current < previous:
		_pop(int((current) / hp_per_heart))


func _rebuild(maximum: int) -> void:
	_max_health = maximum
	for h in _hearts:
		h.queue_free()
	_hearts.clear()

	var count := ceili(float(maximum) / hp_per_heart)
	for i in count:
		var rect := TextureRect.new()
		rect.custom_minimum_size = heart_size
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.pivot_offset = heart_size / 2.0
		add_child(rect)
		_hearts.append(rect)


## Creates a bump effect when the player takes damage
func _pop(index: int) -> void:
	if index < 0 or index >= _hearts.size():
		return
	var heart := _hearts[index]
	var tween := create_tween()
	tween.tween_property(heart, "scale", Vector2(1.3, 1.3), 0.06)
	tween.tween_property(heart, "scale", Vector2.ONE, 0.12)
