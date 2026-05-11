extends Node2D
@onready var kail_gambar = $KailGambar
@onready var riak_air = $RiakAir
func _ready():
	# Saat baru muncul (terbang), riak air disembunyikan dulu
	riak_air.visible = false
# Fungsi ini nanti akan dipanggil oleh Player saat kail tepat menyentuh air
func mendarat_di_air():
	# Munculkan animasi air
	riak_air.visible = true

	# --- TAMBAHKAN BARIS INI ---
	# "default" adalah nama bawaan animasi di Godot. 
	# (Kalau nama animasimu beda, ganti tulisan "default" dengan nama animasimu)
	riak_air.play("RiakAir_2") 
	# ---------------------------

	# Bikin efek ngambang (bobbing) naik-turun perlahan pakai Tween
	var tween = create_tween().set_loops() # set_loops bikin efeknya ngulang terus tanpa henti

	# Gerakkan gambar kail naik 2 pixel selama 1 detik
	tween.tween_property(kail_gambar, "position:y", -2.0, 1.0).as_relative().set_trans(Tween.TRANS_SINE)
	# Gerakkan gambar kail turun 2 pixel selama 1 detik
	tween.tween_property(kail_gambar, "position:y", 2.0, 1.0).as_relative().set_trans(Tween.TRANS_SINE)
