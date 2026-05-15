extends Label

func _ready():
	# Hubungkan sinyal dari GameManager ke fungsi update di sini
	GameManager.time_changed.connect(_on_time_changed)

func _on_time_changed(new_time):
	# Tampilkan waktu dengan format 1 angka di belakang koma
	text = "Waktu: " + str(snapped(new_time, 0.1))
