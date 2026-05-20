extends Node2D

@onready var scroll_container = $ScrollContainer
@onready var credit_text = $ScrollContainer/CreditText
@onready var fade = $Fade

var sedang_scroll = false

func _ready():
	# Setup teks credit
	credit_text.text = _buat_teks_credit()
	
	# Pastikan label cukup lebar dan autowrap
	credit_text.custom_minimum_size.x = 800
	credit_text.size.x = 800
	
	# Posisi awal: di bawah layar
	scroll_container.position = Vector2(240, 750)
	
	# Fade in dari hitam
	fade.visible = true
	fade.color = Color(0, 0, 0, 1)
	var t = create_tween()
	t.tween_property(fade, "color:a", 0.0, 2.0)
	await t.finished
	
	# Mulai scroll ke atas
	sedang_scroll = true
	var tinggi_teks = credit_text.get_minimum_size().y
	var jarak_scroll = 750 + tinggi_teks + 150
	
	var scroll_tween = create_tween()
	scroll_tween.tween_property(scroll_container, "position:y", -tinggi_teks - 150, 14.0).set_trans(Tween.TRANS_LINEAR)
	await scroll_tween.finished
	sedang_scroll = false
	
	# Tunggu sebentar lalu fade out
	await get_tree().create_timer(1.5).timeout
	_kembali_ke_menu()

func _input(event):
	# Skip credit dengan klik atau tekan tombol apapun
	if event is InputEventMouseButton or event is InputEventKey:
		if event.pressed and sedang_scroll:
			_kembali_ke_menu()

func _kembali_ke_menu():
	sedang_scroll = false
	var t = create_tween()
	t.tween_property(fade, "color:a", 1.0, 1.0)
	await t.finished
	GameManager.reset_game()
	get_tree().change_scene_to_file("res://judul.tscn")

func _buat_teks_credit() -> String:
	return """


🎣  KOKOPAREL  🎣
SDGs Goal 14: Life Below Water


━━━━━━━━━━━━━━━━━━━━


DEVELOPED BY


[Nama Anggota 1]
Programmer

[Nama Anggota 2]
Artist

[Nama Anggota 3]
Game Designer

[Nama Anggota 4]
Sound Designer


━━━━━━━━━━━━━━━━━━━━


SPECIAL THANKS


Dosen Pembimbing
[Nama Dosen]

Universitas
[Nama Universitas]

Game Engine
Godot Engine 4.6


━━━━━━━━━━━━━━━━━━━━


Terima Kasih Sudah Bermain!

🐟  🐠  🐡


"""
