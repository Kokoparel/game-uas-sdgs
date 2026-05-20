extends Node2D

const SAMPAH_SCENE = preload("res://sampah.tscn")

# Menggunakan @export supaya angka ini muncul di Inspector Godot (kanan layar)
@export var jeda_muncul = 5.0        # Ubah ke 5.0 atau lebih besar biar lebih jarang
@export var kecepatan_min = 40000.0     # Kecepatan paling lambat
@export var kecepatan_max = 40000.0     # Kecepatan paling cepat (kurangi angka ini kalau terlalu ngebut)
@export var jumlah_sekali_spawn = 1 # Mau berapa sampah muncul berbarengan?

var batas_atas_laut = 540 
var batas_bawah_laut = 610

@onready var timer = $Timer

func _ready():
	# Atur waktu timer sesuai variabel jeda_muncul
	timer.wait_time = jeda_muncul
	timer.start()

func _on_timer_timeout():
	# Loop untuk memunculkan sampah sebanyak jumlah_sekali_spawn
	for i in range(jumlah_sekali_spawn):
		spawn_sampah()

func spawn_sampah():
	var sampah_baru = SAMPAH_SCENE.instantiate()
	var sisi_spawn = randi_range(0, 1)
	var posisi_y_acak = randf_range(batas_atas_laut, batas_bawah_laut)
	
	if sisi_spawn == 0:
		sampah_baru.position = Vector2(-50, posisi_y_acak)
		sampah_baru.direction = 1
	else:
		sampah_baru.position = Vector2(1200, posisi_y_acak)
		sampah_baru.direction = -1
		
	# Gunakan variabel kecepatan yang bisa diatur
	sampah_baru.speed = randf_range(kecepatan_min, kecepatan_max)
	add_child(sampah_baru)
