extends Area2D

# Kecepatan sampah mengapung
var speed = 40.0 
# Arah gerak: 1 (ke kanan), -1 (ke kiri)
var direction = 1 

# Daftar keenam gambar sampahmu
# GANTI "res://assets/..." SESUAI DENGAN LOKASI GAMBARMU DI GODOT YA!
var daftar_gambar = [
	preload("res://assets/botol.png"), 
	preload("res://assets/gabus.png"),
	preload("res://assets/kaleng.png"),
	preload("res://assets/kardus.png"),
	preload("res://assets/masker.png"),
	preload("res://assets/plastik.png")
]

func _ready():
	# Fitur Ajaib: Saat sampah muncul, ambil gambar acak dari daftar di atas
	$Sprite2D.texture = daftar_gambar.pick_random()

func _process(delta):
	# Gerakkan sampah secara horizontal melintasi layar
	position.x += speed * direction * delta
	
	# Hancurkan sampah kalau udah kejauhan biar nggak menuhin memori komputer
	# (Angka 1500 dan -500 ini anggap aja batas kiri dan kanan layarmu)
	if position.x > 1500 or position.x < -500:
		queue_free()

# Fungsi ini yang tadi kita hubungkan lewat fitur Signal
# Di dalam fungsi _on_input_event (saat diklik)
func _on_input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		
		# --- BERI HADIAH WAKTU ---
		GameManager.tambah_waktu(5.0) 
		# -------------------------
		
		queue_free() 

# Fungsi baru yang dipanggil otomatis kalau sampah keluar layar
func _on_visible_on_screen_notifier_2d_screen_exited():
	# --- BERI HUKUMAN WAKTU ---
	# Kita beri hukuman kalau sampah lolos
	GameManager.kurangi_waktu(3.0) 
	# --------------------------
	
	queue_free() # Hapus sampahnya biar gak menuh-menuhin memori
