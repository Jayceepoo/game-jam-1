extends Area2D

var entered = false


func _on_body_entered(body: CharacterBody2D) -> void:
	if body.name == "timmeh":
		get_tree().change_scene_to_file("res://scene/cave.tscn")
