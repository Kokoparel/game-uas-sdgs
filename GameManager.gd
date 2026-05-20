extends Node

signal time_changed(new_time) 
signal game_over_signal 
signal objective_changed(current, target) 
signal day_changed(new_day) 
signal game_won_signal # <--- NAH INI DIA TERSANGKANYA! Tambahkan baris ini!            # Sinyal baru kalau ganti hari

var current_day = 1
var current_time = 60.0 # Day dimulai dari 3 menit (180 detik)
var game_over = false

var fish_caught_today = 0

# --- DATABASE TARGET PER HARI ---
var targets = {
	1: 4,  # Day 1 = 4 ikan
	2: 6,  # Day 2 = 6 ikan
	3: 1  # Day 3 = 10 ikan
}

func _ready():
	# Tunggu sebentar sampai game siap, lalu pancarkan info target ke UI awal
	await get_tree().process_frame
	objective_changed.emit(fish_caught_today, targets[current_day])

func _process(delta):
	if current_time > 0 and not game_over:
		current_time -= delta
		time_changed.emit(current_time)
	elif current_time <= 0 and not game_over:
		current_time = 0
		game_over = true
		time_changed.emit(current_time)
		game_over_signal.emit()
		print("WAKTU HABIS! GAME OVER DI DAY ", current_day)

func tambah_waktu(jumlah):
	if not game_over:
		current_time += jumlah
		time_changed.emit(current_time)

func kurangi_waktu(jumlah):
	if not game_over:
		current_time -= jumlah
		current_time = max(0, current_time) 
		time_changed.emit(current_time)

# --- FUNGSI BARU: MENAMBAH PROGRESS TARGET IKAN ---
func tambah_ikan_objektif():
	if game_over: return
	
	fish_caught_today += 1
	var target_hari_ini = targets[current_day]
	
	# Kabari UI untuk update teks (misal dari 0/4 jadi 1/4)
	objective_changed.emit(fish_caught_today, target_hari_ini)
	print("Progress Day ", current_day, ": ", fish_caught_today, "/", target_hari_ini)
	
	# Cek apakah target hari ini sudah terpenuhi?
	if fish_caught_today >= target_hari_ini:
		lanjut_ke_hari_berikutnya()

# Ganti fungsi lanjut_ke_hari_berikutnya di GameManager.gd
func lanjut_ke_hari_berikutnya():
	game_over = true # Pause waktu
	if current_day < 3:
		print("DAY ", current_day, " SELESAI!")
		game_won_signal.emit() # Kita pakai sinyal ini untuk munculin tombol Winner
	else:
		print("TAMAT!")
		game_won_signal.emit() 

# Fungsi baru untuk beneran pindah hari (dipanggil saat tombol Winner diklik)
func beneran_pindah_hari():
	if current_day < 3:
		current_day += 1
		fish_caught_today = 0
		current_time = 180.0
		game_over = false
		get_tree().reload_current_scene()
	else:
		# Day 3 selesai -> tampilkan Credit Scene
		get_tree().paused = false
		get_tree().change_scene_to_file("res://credit.tscn")

func reset_game():
	current_day = 1
	fish_caught_today = 0
	current_time = 60.0
	game_over = false

# --- DEBUG: Tekan F3 untuk langsung ke Rules ---
func _unhandled_input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_F3:
		print("[DEBUG] Langsung ke Rules!")
		get_tree().paused = false
		get_tree().change_scene_to_file("res://rules.tscn")
