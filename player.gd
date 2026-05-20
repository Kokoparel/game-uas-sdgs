extends CharacterBody2D

@export var speed = 150.0 
@onready var anim = $AnimatedSprite2D 

@onready var ujung_joran = $UjungJoran 
@onready var tali = $TaliPancing 
@onready var ikon_alert = $IkonAlert 

const BOBBER_SCENE = preload("res://bobber.tscn")
const TENSION_MINIGAME_SCENE = preload("res://tension_minigame.tscn")
const BAYANGAN_SCENE = preload("res://bayangan_ikan.tscn") # Memanggil scene bayangan

var is_fishing = false 
var kail_terlempar = false 
var bobber_aktif = null 
var ikan_gigit = false 
var lagi_minigame = false
	
func _ready():
	tali.visible = false 
	ikon_alert.visible = false 

func _physics_process(delta):
	if is_fishing:
		return 

	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * speed
	move_and_slide()
	
	if velocity.length() > 0:
		if velocity.x > 0: 
			anim.play("walk_side")
			anim.flip_h = false
		elif velocity.x < 0: 
			anim.play("walk_side")
			anim.flip_h = true
		elif velocity.y > 0: 
			anim.play("walk_down")
			anim.flip_h = false
		elif velocity.y < 0: 
			anim.play("walk_up")
			anim.flip_h = false
	else:
		anim.play("idle_down")
		anim.flip_h = false

func _process(delta):
	if kail_terlempar and bobber_aktif != null:
		tali.clear_points() 
		tali.add_point(ujung_joran.position) 
		var posisi_lokal_bobber = tali.to_local(bobber_aktif.global_position)
		tali.add_point(posisi_lokal_bobber)

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_pos = get_global_mouse_position()
		
		# --- SCANNER PENDETEKSI SAMPAH ---
		var space_state = get_world_2d().direct_space_state
		var query = PhysicsPointQueryParameters2D.new()
		query.position = mouse_pos
		query.collide_with_areas = true
		
		var hasil_klik = space_state.intersect_point(query)
		if hasil_klik.size() > 0:
			for objek in hasil_klik:
				if objek.collider is Area2D: 
					return 
		# ---------------------------------
		
		if not is_fishing:
			# --- CEK APAKAH MANCING KE LAUT ---
			# Tembakkan sinar (raycast) dari player ke titik klik
			var ray_query = PhysicsRayQueryParameters2D.create(global_position, mouse_pos)
			ray_query.exclude = [get_rid()] # Abaikan tubuh player
			var ray_result = space_state.intersect_ray(ray_query)
			
			# Jika sinar menabrak garis tepi kapal, berarti kursor ada di LUAR kapal (di laut)!
			# Jika kosong (tidak ada yang ditabrak), berarti klik masih di dalam kapal.
			if ray_result.is_empty():
				print("Kail jatuh di kapal! Klik area di luar kapal (laut).")
				return
			# ----------------------------------
			
			mulai_mancing()
		elif is_fishing and not lagi_minigame:
			tarik_pancingan()

			
func mulai_mancing():
	is_fishing = true 
	ikan_gigit = false 
	ikon_alert.visible = false 
	velocity = Vector2.ZERO 
	
	anim.play("throw_down")
	await anim.animation_finished
	
	bobber_aktif = BOBBER_SCENE.instantiate()
	get_tree().current_scene.add_child(bobber_aktif) 
	bobber_aktif.global_position = ujung_joran.global_position
	
	kail_terlempar = true 
	tali.visible = true   
	
	var target_jatuh = bobber_aktif.global_position + Vector2(0, 200) 

	
	var tween = create_tween()
	tween.tween_property(bobber_aktif, "global_position", target_jatuh, 0.4)\
		.set_ease(Tween.EASE_OUT)\
		.set_trans(Tween.TRANS_QUAD)
		
	await tween.finished
	
	if bobber_aktif != null:
		bobber_aktif.mendarat_di_air()
		
		# --- SISTEM BAYANGAN IKAN & TIMER ---
		var waktu_tunggu = randf_range(3.0, 6.0) # Total waktu nunggu
		var durasi_berenang = 1.5 # Waktu bayangan nyamperin kail
		var waktu_sebelum_muncul = waktu_tunggu - durasi_berenang 
		
		print("Plung! Menunggu ikan...")
		
		# 1. Tunggu sampai bayangan harus muncul
		await get_tree().create_timer(waktu_sebelum_muncul).timeout
		
		# 2. Cek apakah pemain keburu narik pancingan duluan?
		if not kail_terlempar or bobber_aktif == null:
			return # Batalkan kemunculan ikan
			
		# 3. Spawn Bayangan Ikan
		var bayangan = BAYANGAN_SCENE.instantiate()
		get_tree().current_scene.add_child(bayangan)
		
		# --- TAMBAHIN BARIS INI BIAR ANIMASINYA MAIN ---
		bayangan.get_node("AnimatedSprite2D").play("bayangan_ikan")
		# -----------------------------------------------
		
		# Taruh bayangan di posisi acak di sekitar bobber
		var offset_acak = Vector2(randf_range(-60, 60), randf_range(40, 80))
		bayangan.global_position = bobber_aktif.global_position + offset_acak
		
		# 4. Animasikan bayangan berenang menuju bobber
		var tween_ikan = create_tween()
		tween_ikan.tween_property(bayangan, "global_position", bobber_aktif.global_position, durasi_berenang)
		
		await tween_ikan.finished
		
		# 5. Cek lagi, siapa tau ditarik pas ikannya lagi berenang
		if not kail_terlempar or bobber_aktif == null:
			bayangan.queue_free()
			return
			
		# 6. Ikan sampai! Hapus bayangan (seolah nyelam gigit kail)
		bayangan.queue_free()
		
		# 7. MUNCULKAN IKON "!"
		ikan_gigit = true
		ikon_alert.visible = true 
		
		var tween_alert = create_tween()
		tween_alert.tween_property(ikon_alert, "position:y", -10.0, 0.1).as_relative().set_trans(Tween.TRANS_BOUNCE)
		tween_alert.tween_property(ikon_alert, "position:y", 10.0, 0.1).as_relative().set_trans(Tween.TRANS_BOUNCE)
		
		print("IKAN GIGIT! CEPAT TARIK!")

func tarik_pancingan():
	# --- 1. LANGSUNG KUNCI GEMBOK DI SINI ---
	# Biar pas animasi narik jalan, klik player diabaikan
	lagi_minigame = true 
	# ----------------------------------------
	
	ikon_alert.visible = false

	# Bersihkan laut (hapus kail dan tali)
	if bobber_aktif != null:
		bobber_aktif.queue_free()
		bobber_aktif = null
		
	kail_terlempar = false 
	tali.visible = false   
	
	# Mainkan animasi narik
	anim.play("retrieve_down")
	await anim.animation_finished
	
	# --- PERCABANGAN LOGIKA ---
	if ikan_gigit:
		print("DAPAT IKAN! Masuk ke Tension Minigame...")
		
		var minigame = TENSION_MINIGAME_SCENE.instantiate()
		get_tree().current_scene.add_child(minigame)
		
		minigame.mulai_minigame(0, global_position) 
		
		# (Gembok dibiarkan terkunci, nanti dibuka oleh tension_minigame.gd saat selesai)
	else:
		print("YAH, DITARIK TERLALU CEPAT / KOSONG!")
		is_fishing = false 
		
		# --- 2. BUKA GEMBOKNYA DI SINI! ---
		# Biar player bisa mancing lagi dengan normal!
		lagi_minigame = false 
		# ----------------------------------
		
func _on_tombol_buku_pressed():
	# Pause gamenya biar waktu mancing gak jalan pas lagi baca!
	get_tree().paused = true 
	
	# Panggil bukunya
	var buku = preload("res://buku_panduan.tscn").instantiate()
	get_tree().current_scene.add_child(buku)
