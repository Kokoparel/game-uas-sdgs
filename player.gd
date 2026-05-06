extends CharacterBody2D

@export var speed = 150.0 
@onready var anim = $AnimatedSprite2D 

func _physics_process(delta):
	# 1. Mengambil input dari tombol arah (WASD / Panah)
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * speed
	
	# 2. Menggerakkan karakter
	move_and_slide()
	
	# 3. Mengatur Animasi dan POSISI GAMBAR
	if velocity.length() > 0:
		if velocity.x > 0: 
			# Jalan ke Kanan
			anim.play("walk_side")
			anim.flip_h = false # Gambar tidak dibalik
			# Ganti angka di bawah ini untuk menggeser gambar (X, Y)
			anim.position = Vector2(-5, 5) 
			
		elif velocity.x < 0: 
			# Jalan ke Kiri
			anim.play("walk_side")
			anim.flip_h = true # Gambar dibalik menghadap kiri
			# Ganti angka di bawah ini, biasanya nilai X-nya dibalik dari yang kanan
			anim.position = Vector2(5, 5) 
			
		elif velocity.y > 0: 
			# Jalan ke Bawah (Ke arah layar)
			anim.play("walk_down")
			anim.flip_h = false
			# Asumsi walk_down sejajar dengan idle_down, jadi tetap 0,0
			anim.position = Vector2(0, 0) 
			
		elif velocity.y < 0: 
			# Jalan ke Atas (Membelakangi layar)
			anim.play("walk_up")
			anim.flip_h = false
			# Ganti angka di bawah ini kalau walk_up juga agak geser
			anim.position = Vector2(-3, 8) 
	else:
		# Saat karakter diam, kembalikan ke animasi idle
		anim.play("idle_down")
		anim.flip_h = false
		# SANGAT PENTING: Kembalikan posisi ke titik tengah asli
		anim.position = Vector2(0, 0)
