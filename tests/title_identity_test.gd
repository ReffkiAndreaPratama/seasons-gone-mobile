extends SceneTree
## Uji identitas di credits title screen tanpa merusak menu.
## Jalankan: godot --headless --path . --script res://tests/title_identity_test.gd

var _failures: int = 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var title: Node = load("res://title_screen.tscn").instantiate()
	root.add_child(title)
	await process_frame

	var credits: Control = title.get_node("%CreditsContainer")
	var team: Label = credits.get_node("TabContainer/Team")
	var footer: Label = title.get_node("CanvasLayer/Control/MobilePortCredit")

	_check("credits tersembunyi di awal", not credits.visible)
	_check("nama Reffki ada di credits", team.text.contains("Reffki Andrea Pratama"))
	_check("handle GitHub ada di credits", team.text.contains("ReffkiAndreaPratama"))
	_check("footer identitas tampil di menu", footer.visible and footer.text.contains("Reffki Andrea Pratama"))

	title._on_credits_pressed()
	_check("credits bisa dibuka", credits.visible)
	title._on_credits_back_pressed()
	_check("credits bisa ditutup", not credits.visible)

	if _failures == 0:
		print("SEMUA TEST IDENTITAS LULUS")
	quit(_failures)


func _check(label: String, ok: bool) -> void:
	if ok:
		print("  OK  ", label)
	else:
		_failures += 1
		printerr("  GAGAL  ", label)
