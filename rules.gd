extends Node2D

@onready var fade = $Fade

func _ready():
	# Fade in
	fade.color = Color(0, 0, 0, 1)
	var t = create_tween()
	t.tween_property(fade, "color:a", 0.0, 1.0)

func _on_tombol_mulai_pressed():
	# Fade out lalu pindah ke gameplay
	var t = create_tween()
	t.tween_property(fade, "color:a", 1.0, 0.8)
	await t.finished
	get_tree().change_scene_to_file("res://water.tscn")
