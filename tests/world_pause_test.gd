extends SceneTree
## Uji integrasi: scene World bisa dimuat dan pause menu bisa dibuka/tutup.
## Jalankan: godot --headless --path . --script res://tests/world_pause_test.gd

var _failures: int = 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var world: Node = load("res://world/world.tscn").instantiate()
	root.add_child(world)
	# _ready() baru dipanggil setelah frame berikutnya pada skrip SceneTree.
	await process_frame

	var pause_menu: Control = world.get_node("GeneralUI/PauseMenu")
	var mobile: Control = world.get_node("HUD/MobileControls")

	_check("pause menu ditemukan", pause_menu != null)
	_check("kontrol mobile ditemukan", mobile != null)
	_check("joystick ada", mobile.get_node_or_null("Joystick") != null)

	pause_menu.OpenMenu()
	_check("game ter-pause saat menu dibuka", paused)
	pause_menu.CloseMenu()
	_check("game lanjut saat menu ditutup", not paused)

	var tile_map = world.get_node("WorldTileMap")
	_check("tilemap punya selector", tile_map.has_valid_selector() == false)

	if _failures == 0:
		print("SEMUA TEST DUNIA LULUS")
	quit(_failures)


func _check(label: String, ok: bool) -> void:
	if ok:
		print("  OK  ", label)
	else:
		_failures += 1
		printerr("  GAGAL  ", label)
