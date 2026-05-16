extends CanvasLayer

@onready var texture_halaman = $BingkaiBuku/TextureHalaman

# Masukkan semua gambar halaman yang dibuat kelompokmu ke sini secara berurutan!
var halaman_assets = [
	preload("res://Assets/Buku TIdak Dilindungi/iwak aman.png"),
	preload("res://Assets/Buku TIdak Dilindungi/iwak aman_Bass.png"), 
	preload("res://Assets/Buku TIdak Dilindungi/iwak aman_catfish.png"), 
	preload("res://Assets/Buku TIdak Dilindungi/iwak aman_goldfish.png"), 
	preload("res://Assets/Buku TIdak Dilindungi/iwak aman_pufferfiish.png"), 
	preload("res://Assets/Buku TIdak Dilindungi/iwak aman_rainbow.png"),
	preload("res://Assets/Buku Dilindungi/iwak dilindungi_angelfish.png"),  
	preload("res://Assets/Buku Dilindungi/iwak dilindungi_clownfish.png"),
	preload("res://Assets/Buku Dilindungi/iwak dilindungi_crab.png"),
	preload("res://Assets/Buku Dilindungi/iwak dilindungi_surgeonfish.png")   
	# Tambahkan terus sesuai jumlah gambarmu, pisahkan dengan koma
]

var index_sekarang = 0

func _ready():
	# Langsung tampilkan halaman pertama saat dibuka
	update_tampilan()
	
	# Sambungkan tombol-tombolnya (bisa juga pakai menu Node di kanan)
	$BingkaiBuku/TombolNext.pressed.connect(_on_next_pressed)
	$BingkaiBuku/TombolPrev.pressed.connect(_on_prev_pressed)
	$BingkaiBuku/TombolTutup.pressed.connect(_on_tutup_pressed)

func update_tampilan():
	# Ganti gambar halaman sesuai urutan index
	texture_halaman.texture = halaman_assets[index_sekarang]
	
	# Sembunyikan tombol Prev kalau lagi di halaman pertama
	$BingkaiBuku/TombolPrev.visible = (index_sekarang > 0)
	
	# Sembunyikan tombol Next kalau lagi di halaman terakhir
	$BingkaiBuku/TombolNext.visible = (index_sekarang < halaman_assets.size() - 1)

func _on_next_pressed():
	if index_sekarang < halaman_assets.size() - 1:
		$SuaraKertas.play() # <--- TAMBAHIN INI
		index_sekarang += 1
		update_tampilan()

func _on_prev_pressed():
	if index_sekarang > 0:
		$SuaraKertas.play() # <--- TAMBAHIN INI
		index_sekarang -= 1
		update_tampilan()

func _on_tutup_pressed():
	get_tree().paused = false # Jalankan game lagi
	queue_free() # Tutup bukunya
