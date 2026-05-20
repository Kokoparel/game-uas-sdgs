extends Node2D

@onready var tombol_mulai = $TombolMulai
@onready var judul = $JudulRedTransparent

func _ready():
	tombol_mulai.pressed.connect(_on_start_pressed)
	
	# Efek logo melayang (bobbing)
	var tween = create_tween().set_loops()
	var pos_awal = judul.position
	
	# Logo naik secara halus
	tween.tween_property(judul, "position:y", pos_awal.y - 15, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# Logo turun kembali ke asal
	tween.tween_property(judul, "position:y", pos_awal.y, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_start_pressed():
	# Nonaktifkan tombol agar tidak diklik berkali-kali
	tombol_mulai.disabled = true
	get_tree().change_scene_to_file("res://cutscene_intro.tscn")
