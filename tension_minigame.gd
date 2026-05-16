extends CanvasLayer 

const POPUP_IKAN_SCENE = preload("res://popup_ikan.tscn") # Taruh ini paling atas script!

@onready var background_bar = $BackgroundBar
@onready var zona_hijau = $BackgroundBar/ZonaHijau
@onready var ikan_target = $BackgroundBar/IkanTarget
@onready var bar_tangkapan = $BarTangkapan

@export var kecepatan_pemain = 400.0 
@export var kecepatan_ikan = 150.0   
@export var kecepatan_bar_naik = 25.0 
@export var kecepatan_bar_turun = 15.0
@export var batas_kiri = 10.0  # Atur ini di Inspector nanti
@export var batas_kanan = 10.0 # Atur ini di Inspector juga 

var input_pemain = 0.0
var progress_tangkapan = 0.0
var target_posisi_ikan = 0.0
var waktu_acak_ikan = 0.0
var is_active = false 

var limit_kiri = 0.0
var limit_kanan = 0.0
var limit_kanan_ikan = 0.0

func _ready():
	hide()
	set_process(false)

func mulai_minigame(tingkat_kesulitan_ikan, posisi_player = Vector2.ZERO):
	progress_tangkapan = 15.0 
	is_active = true
	
	if posisi_player != Vector2.ZERO:
		var kamera = get_viewport().get_camera_2d()
		var screen_pos = Vector2.ZERO
		
		if kamera:
			screen_pos = kamera.get_canvas_transform() * posisi_player
		else:
			screen_pos = posisi_player
		
		# --- FIX 1: UI Melayang Lebih Tinggi (-230) ---
		background_bar.global_position = screen_pos + Vector2(-background_bar.size.x / 2 * background_bar.scale.x, -200)
		# Bar progress ngikut nempel di bawah bingkai utama coklat
		bar_tangkapan.global_position = background_bar.global_position + Vector2(0, (background_bar.size.y + 10) * background_bar.scale.y)

	# --- FIX 2: Perhitungan Batas Menggunakan Ukuran Asli ---
	# Ambil ukuran asli tekstur gambarnya, jangan pakai .size (karena .size berubah kalau di-stretch)
# Gunakan .size.x kembali (ini ukuran kotak UI aslinya)
	var bg_width = background_bar.size.x
	var green_width = zona_hijau.size.x
	var ikan_width = ikan_target.size.x
	
	# --- PERBAIKAN: Gunakan variabel yang bisa diatur dari luar ---
	limit_kiri = batas_kiri
	limit_kanan = bg_width - green_width - batas_kanan
	limit_kanan_ikan = bg_width - ikan_width - batas_kanan
	# --------------------------------------------------------------
	
	# Reset posisi ke tengah
	zona_hijau.position.x = (bg_width / 2.0) - (green_width / 2.0)
	ikan_target.position.x = (bg_width / 2.0) - (ikan_width / 2.0)
	target_posisi_ikan = ikan_target.position.x
	
	$BGMMini.play() # <--- NYALAKAN BGM TEGANG	
	var bgm_idle = get_tree().current_scene.get_node_or_null("BGMIdle")
	if bgm_idle:
		bgm_idle.stop()
		
	show()
	set_process(true)
	print("--- TENSION MINIGAME DIMULAI! ---")

func _process(delta):
	if not is_active:
		return
		
	input_pemain = Input.get_axis("ui_left", "ui_right") 
	zona_hijau.position.x += input_pemain * kecepatan_pemain * delta
	zona_hijau.position.x = clamp(zona_hijau.position.x, limit_kiri, limit_kanan)
	
	waktu_acak_ikan -= delta
	if waktu_acak_ikan <= 0:
		target_posisi_ikan = randf_range(limit_kiri, limit_kanan_ikan) 
		waktu_acak_ikan = randf_range(0.5, 1.5) 
		
	ikan_target.position.x = move_toward(ikan_target.position.x, target_posisi_ikan, kecepatan_ikan * delta)
	
	# --- CEK JARAK (Gunakan .size agar lebih aman dari null) ---
	var pusat_hijau = zona_hijau.position.x + (zona_hijau.size.x / 2.0)
	var pusat_ikan = ikan_target.position.x + (ikan_target.size.x / 2.0)
	
	var jarak = abs(pusat_hijau - pusat_ikan)
	var setengah_lebar_zona = zona_hijau.size.x / 2.0
	
	if jarak <= setengah_lebar_zona:
		progress_tangkapan += kecepatan_bar_naik * delta
	else:
		progress_tangkapan -= kecepatan_bar_turun * delta
		
	progress_tangkapan = clamp(progress_tangkapan, 0, 100)
	bar_tangkapan.value = progress_tangkapan
	
	if progress_tangkapan >= 100:
		selesai_minigame(true) 
	elif progress_tangkapan <= 0:
		selesai_minigame(false) 

func selesai_minigame(berhasil_tangkap):
	is_active = false
	set_process(false)
	hide() 
	
	$BGMMini.stop() # <--- MATIKAN BGM TEGANG
	
	if berhasil_tangkap:
		print("!!! MENANG !!! IKAN TERCIDUK!")
		# --- PANGGIL POPUP GACHA ---
		var popup = POPUP_IKAN_SCENE.instantiate()
		get_tree().current_scene.add_child(popup)
		popup.munculkan_ikan()
		# ---------------------------
	else:
		print("YAH, IKANNYA LEPAS!")
		# Kalau kalah, langsung lepasin player biar bisa mancing lagi
		# ... (di dalam tension_minigame.gd) ...
		$SuaraGagal.play() # <--- BUNYIKAN SUARA GAGAL
		# --- BARU: Hidupkan lagi musik santai kapal karena gak jadi dapet ikan ---
		var bgm_idle = get_tree().current_scene.get_node_or_null("BGMIdle")
		if bgm_idle:
			bgm_idle.play()
			
		var player = get_tree().current_scene.get_node_or_null("Player") 
		if player:
			player.is_fishing = false
			player.lagi_minigame = false # <--- BUKA KUNCINYA DI SINI
