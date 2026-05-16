extends Label

func _ready():
	# Hubungkan ke sinyal objektif di GameManager
	GameManager.objective_changed.connect(_on_objective_changed)
	# Update teks awal secara manual saat game baru berjalan
	text = "Day " + str(GameManager.current_day) + " | Target: " + str(GameManager.fish_caught_today) + "/" + str(GameManager.targets[GameManager.current_day])

func _on_objective_changed(current, target):
	# Otomatis terpanggil setiap kali jumlah tangkapan bertambah atau hari berganti
	text = "Day " + str(GameManager.current_day) + " | Target: " + str(current) + "/" + str(target)
