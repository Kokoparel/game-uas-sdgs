extends Node2D

@onready var color_rect = $ColorRect
@onready var dialog_box = $DialogBox
@onready var kapal = $Kapal

func _ready():
	var player_scene = preload("res://player.tscn")
	var player = player_scene.instantiate()
	add_child(player)
	
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	
	player.position = Vector2(150, 800)
	var anim = player.get_node("AnimatedSprite2D")
	
	# Pastikan ColorRect terlihat untuk transisi fade in
	color_rect.visible = true
	color_rect.color = Color(0, 0, 0, 1)
	
	_mainkan_cutscene(player, anim)

func tampilkan_dialog(player: Node2D, teks: String, durasi: float):
	dialog_box.text = teks
	# Lebar box adalah 320, jadi -160 untuk di tengah. Y diletakkan cukup tinggi agar walau wrap ke bawah tidak menutupi muka.
	dialog_box.global_position = player.global_position + Vector2(-160, -130)
	
	var t = create_tween()
	t.tween_property(dialog_box, "modulate:a", 1.0, 0.3)
	await get_tree().create_timer(durasi).timeout
	var t2 = create_tween()
	t2.tween_property(dialog_box, "modulate:a", 0.0, 0.3)
	await t2.finished

func _mainkan_cutscene(player, anim):
	# 1. Fade In
	var t1 = create_tween()
	t1.tween_property(color_rect, "color:a", 0.0, 1.5)
	await t1.finished
	
	# 2. Jalan dari bawah (area darat sebelah kiri) ke atas
	anim.play("walk_up")
	var t2 = create_tween()
	t2.tween_property(player, "position:y", 410.0, 2.5)
	await t2.finished
	
	# 2.5 Berbelok ke kanan menuju ujung pantai (arah perahu)
	anim.play("walk_side")
	anim.flip_h = false
	var t2_5 = create_tween()
	t2_5.tween_property(player, "position:x", 260.0, 1.5)
	await t2_5.finished
	
	# 3. Diam
	anim.play("idle_down")
	
	# 4. Dialog pertama
	await tampilkan_dialog(player, "woi jemboooot", 3.5)
	await tampilkan_dialog(player, "info mancing mania lekku", 3.5)
	
	# 5. Lompat ke kapal
	anim.play("walk_side")
	var t3 = create_tween()
	t3.tween_property(player, "position:x", 480.0, 1.0)
	
	var t4 = create_tween()
	t4.tween_property(player, "position:y", 350.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t4.tween_property(player, "position:y", 410.0, 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await t3.finished
	
	anim.play("idle_down")
	
	# 6. Player sudah mendarat di kapal
	
	# 7. Dialog kedua
	await tampilkan_dialog(player, "Ayo berangkat!", 2.0)
	
	# 8. Kapal berjalan menjauh (ke arah atas kanan laut)
	kapal.get_node("AnimatedSprite2D").play("moving")
	
	var tujuan_gerak = Vector2(400, -200)
	var t5_kapal = create_tween()
	t5_kapal.tween_property(kapal, "position", kapal.position + tujuan_gerak, 4.0)
	
	var t5_player = create_tween()
	t5_player.tween_property(player, "position", player.position + tujuan_gerak, 4.0)
	
	# 9. Setengah perjalanan kapal, mulai turunkan layar hitam
	await get_tree().create_timer(2.0).timeout
	var t6 = create_tween()
	t6.tween_property(color_rect, "color:a", 1.0, 1.5)
	await t6.finished
	
	# 10. Lanjut ke rules sebelum bermain
	get_tree().change_scene_to_file("res://rules.tscn")
