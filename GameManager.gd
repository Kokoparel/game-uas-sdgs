extends Node

signal time_changed(new_time) 
signal game_over_signal # --- BARU: Sinyal alarm kalau waktu habis ---

var current_time = 60.0 
var game_over = false

func _process(delta):
	if current_time > 0 and not game_over:
		current_time -= delta
		time_changed.emit(current_time)
	elif current_time <= 0 and not game_over:
		current_time = 0
		game_over = true
		time_changed.emit(current_time) # Update label biar nulis angka 0
		game_over_signal.emit()         # --- BARU: Bunyikan alarm game over! ---
		print("WAKTU HABIS! GAME OVER")

func tambah_waktu(jumlah):
	if not game_over: # Biar gak nambah waktu pas udah mati
		current_time += jumlah
		time_changed.emit(current_time)

func kurangi_waktu(jumlah):
	if not game_over:
		current_time -= jumlah
		current_time = max(0, current_time) 
		time_changed.emit(current_time)

# --- BARU: Fungsi untuk mereset waktu saat game diulang ---
func reset_game():
	current_time = 60.0
	game_over = false
