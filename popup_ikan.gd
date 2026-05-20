extends CanvasLayer

@onready var gambar_ikan = $BingkaiPopup/GambarIkan
@onready var tombol_keep = $BingkaiPopup/TombolKeep
@onready var tombol_release = $BingkaiPopup/TombolRelease
@onready var cahaya = $BingkaiPopup/EfekCahaya
	
var ikan_terpilih = {}

# --- DATABASE IKAN (Mesin Gacha) ---
# Trik: Untuk mengisi "gambar", klik kanan file gambar ikannya di panel FileSystem Godot -> Copy Path.
# Lalu paste ke dalam tanda kutip preload("...").
var database_ikan = [
	# --- CONTOH IKAN DILINDUNGI ---
	{
		"nama": "Angelfish", 
		"gambar": preload("res://Assets/Dilindungi/Angelfish Outline.png"), 
		"dilindungi": true
	},
	{
		"nama": "Clownfish", 
		"gambar": preload("res://Assets/Dilindungi/Clownfish Outline.png"), 
		"dilindungi": true
	},
	{
		"nama": "Crab", 
		"gambar": preload("res://Assets/Dilindungi/Crab - Dungeness Outline.png"), 
		"dilindungi": true
	},
	{
		"nama": "Surgeonfish", 
		"gambar": preload("res://Assets/Dilindungi/Surgeonfish Outline.png"), 
		"dilindungi": true
	},
	# --- CONTOH IKAN BIASA ---
	{
		"nama": "Anchovy", 
		"gambar": preload("res://Assets/Tidak Dilindungi/Anchovy Outline.png"), 
		"dilindungi": false
	},
	{
		"nama": "Bass", 
		"gambar": preload("res://Assets/Tidak Dilindungi/Bass Outline.png"), 
		"dilindungi": false
	},
	{
		"nama": "Catfish", 
		"gambar": preload("res://Assets/Tidak Dilindungi/Catfish Outline.png"), 
		"dilindungi": false
	},
	{
		"nama": "Goldfish", 
		"gambar": preload("res://Assets/Tidak Dilindungi/Goldfish Outline.png"), 
		"dilindungi": false
	},
	{
		"nama": "Pufferfish", 
		"gambar": preload("res://Assets/Tidak Dilindungi/Pufferfish Outline.png"), 
		"dilindungi": false
	},
	{
		"nama": "Rainbow Trout", 
		"gambar": preload("res://Assets/Tidak Dilindungi/Rainbow Trout Outline.png"), 
		"dilindungi": false
	}
]

func _ready():
	# Pastikan popup ini bisa diklik saat game sedang di-pause
	process_mode = Node.PROCESS_MODE_ALWAYS 
	
	hide()
	
	# Sambungkan tombol ke fungsi
	tombol_keep.pressed.connect(_on_keep_ditekan)
	tombol_release.pressed.connect(_on_release_ditekan)

# Fungsi ini akan dipanggil saat kita MENANG minigame tarik-tarikan
func munculkan_ikan():
	# 1. Kocok Gacha Ikan!
	var index_acak = randi() % database_ikan.size()
	ikan_terpilih = database_ikan[index_acak]
	
	# 2. Tampilkan visualnya
	gambar_ikan.texture = ikan_terpilih["gambar"]
	print("GACHA DAPAT: ", ikan_terpilih["nama"])
	
# --- POLIPING: Jreng! Cahaya meledak ---
	cahaya.restart() 
	
	# KUNCI POSISI: Paksa partikel pindah ke titik tengah gambar ikan!
	# (Ganti 'gambar_ikan' dengan nama variabel TextureRect ikan kamu)
	cahaya.global_position = gambar_ikan.global_position + (gambar_ikan.size / 2)
	
	cahaya.emitting = true
	
	# 3. Munculkan UI dan Pause game (biar waktu berhenti saat milih)
	$SuaraMenang.play() # <--- TAMBAHIN INI
	show()
	get_tree().paused = true

# Fungsi untuk menutup popup
# Fungsi untuk menutup popup
func tutup_popup():
	hide()
	get_tree().paused = false # Jalankan waktu lagi DULUAN sebelum scene ngerefresh
	
	# Lepaskan player biar bisa gerak/mancing lagi
# ... (di dalam popup_ikan.gd) ...
# --- BARU: Hidupkan lagi musik santai kapal pas balik main ---
	var bgm_idle = get_tree().current_scene.get_node_or_null("BGMIdle")
	if bgm_idle:
		bgm_idle.play()
		
	var player = get_tree().current_scene.get_node_or_null("Player")
	if player:
		player.is_fishing = false
		player.lagi_minigame = false # <--- BUKA JUGA DI SINI BIAR AMAN
		
	# Hancurkan popup ini dari memori biar gak numpuk jadi sampah
	queue_free() 

# --- LOGIKA TOMBOL ---
func _on_keep_ditekan():
	print("Memilih KEEP: ", ikan_terpilih["nama"])
	var dilindungi = ikan_terpilih["dilindungi"]
	
	# 1. TUTUP POPUP DULUAN (Biar aman dari crash)
	tutup_popup()
	
	# 2. BARU PROSES DATANYA
	if dilindungi:
		print("❌ SALAH! Ikan dilindungi malah disimpan! HUKUMAN: -5 Detik!")
		GameManager.kurangi_waktu(5.0)
	else:
		print("✅ BENAR! Ikan biasa disimpan! Masuk ke target objektif hari ini.")
		GameManager.tambah_ikan_objektif() 

func _on_release_ditekan():
	print("Memilih RELEASE: ", ikan_terpilih["nama"])
	var dilindungi = ikan_terpilih["dilindungi"]
	
	# 1. TUTUP POPUP DULUAN
	tutup_popup()
	
	# 2. BARU PROSES DATANYA
	if dilindungi:
		print("✅ BENAR! Ikan dilindungi dilepas! HADIAH: +5 Detik!")
		GameManager.tambah_waktu(5.0)
	else:
		print("〰️ Ikan biasa dilepas. (Netral)")
