extends TextureButton

# --- BARU: Ambil referensi ke kain hitam ---
# Ambil node OverlayGelap yang ada di atas kita tadi
@onready var overlay = get_parent().get_node("OverlayGelap")

func _ready():
	hide()
	# --- BARU: Ikut sembunyikan kain hitam di awal ---
	overlay.hide()
	
	GameManager.game_over_signal.connect(_munculkan_layar)
	pressed.connect(_on_tombol_ditekan)

func _munculkan_layar():
	show() 
	# --- BARU: Munculkan kain hitam pas mati ---
	overlay.show() 
	
	get_tree().paused = true 

func _on_tombol_ditekan():
	# Biarkan paused jadi false dulu biar scene bisa reload
	get_tree().paused = false 
	# Nggak perlu hide() manual, karena reload_current_scene bakal ngereset semuanya
	GameManager.reset_game()  
	get_tree().reload_current_scene()
