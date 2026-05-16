extends CanvasLayer

@onready var tombol = $TombolPindah
@onready var overlay = $ColorRect

# Masukkan aset Day 1, 2, 3 ke sini urut
var assets_day = [
	preload("res://Assets/Day 1.png"),
	preload("res://Assets/Day 2.png"),
	preload("res://Assets/Day 3.png")
]
var asset_winner = preload("res://Assets/winner.png")

var mode_menang = false

func _ready():
	hide()
	# Hubungkan sinyal
	GameManager.game_won_signal.connect(_on_menang)
	tombol.pressed.connect(_on_tombol_diklik)
	
	# --- CEK: Apakah ini awal hari? ---
	# Kalau awal hari (Target masih 0), munculin tulisan Day 1/2/3
	if GameManager.fish_caught_today == 0:
		munculkan_day_intro()

func munculkan_day_intro():
	mode_menang = false
	# Pilih gambar Day berdasarkan day sekarang (dikurang 1 karena array mulai dari 0)
	tombol.texture_normal = assets_day[GameManager.current_day - 1]
	show()
	get_tree().paused = true

func _on_menang():
	mode_menang = true
	tombol.texture_normal = asset_winner
	show()
	get_tree().paused = true

func _on_tombol_diklik():
	if mode_menang:
		# Kalau tadi yang muncul Winner, suruh GameManager pindah hari
		get_tree().paused = false
		GameManager.beneran_pindah_hari()
	else:
		# Kalau tadi yang muncul Day 1/2/3, cukup tutup layarnya dan mulai main
		hide()
		get_tree().paused = false
