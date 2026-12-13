extends Node

signal modifiers_changed

const BASE_PLAYER_HEALTH := 6   # 3 hearts
const BASE_BOSS_HEALTH := 100

var player_health_bonus: Dictionary = {}
var boss_health_bonus: Dictionary = {}


func add_player_bonus(id: String, amount: int) -> void:
	player_health_bonus[id] = amount
	modifiers_changed.emit()


func add_boss_bonus(id: String, amount: int) -> void:
	boss_health_bonus[id] = amount   # negative = boss gets weaker
	modifiers_changed.emit()


func get_player_max_health() -> int:
	var total := BASE_PLAYER_HEALTH
	for v in player_health_bonus.values():
		total += v
	return total


func get_boss_max_health() -> int:
	var total := BASE_BOSS_HEALTH
	for v in boss_health_bonus.values():
		total += v
	return max(total, 1)
