extends TextureButton

# Muat scene buku yang barusan kamu bikin
const BUKU_PANDUAN = preload("res://buku_panduan.tscn")

func _ready():
	# Dengarkan kalau tombol ini diklik
	pressed.connect(_on_tombol_ditekan)

func _on_tombol_ditekan():
	# 1. Hentikan waktu mancing biar pemain bisa baca dengan tenang!
	get_tree().paused = true 
	
	# 2. Munculkan bukunya ke layar
	var buku = BUKU_PANDUAN.instantiate()
	get_tree().current_scene.add_child(buku)
