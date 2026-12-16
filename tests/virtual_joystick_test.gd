extends SceneTree
## Uji cepat joystick virtual: sentuhan harus menggerakkan aksi ui_*.
## Jalankan: godot --headless --path . --script res://tests/virtual_joystick_test.gd

var _failures: int = 0


func _initialize() -> void:
	var joy: Control = preload("res://ui/mobile/virtual_joystick.gd").new()
	joy.size = Vector2(120, 120)
	joy.position = Vector2.ZERO
	root.add_child(joy)

	# Sentuh bagian kanan joystick -> ui_right aktif.
	var press := InputEventScreenTouch.new()
	press.index = 0
	press.pressed = true
	press.position = Vector2(110, 60)
	joy._input(press)
	_check("kanan aktif", Input.get_action_strength("ui_right") > 0.9)
	_check("kiri mati", Input.get_action_strength("ui_left") < 0.1)

	# Geser ke kiri atas -> ui_left dan ui_up aktif, kanan mati.
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = Vector2(10, 10)
	joy._input(drag)
	_check("kiri aktif", Input.get_action_strength("ui_left") > 0.6)
	_check("atas aktif", Input.get_action_strength("ui_up") > 0.6)
	_check("kanan mati", Input.get_action_strength("ui_right") < 0.1)

	# Sentuhan kedua tidak boleh mencuri joystick.
	var second := InputEventScreenTouch.new()
	second.index = 1
	second.pressed = true
	second.position = Vector2(110, 60)
	joy._input(second)
	_check("multi-touch diabaikan", Input.get_action_strength("ui_left") > 0.6)

	# Lepas -> semua aksi mati.
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.pressed = false
	release.position = Vector2(10, 10)
	joy._input(release)
	_check("lepas: kanan mati", Input.get_action_strength("ui_right") < 0.01)
	_check("lepas: kiri mati", Input.get_action_strength("ui_left") < 0.01)
	_check("lepas: atas mati", Input.get_action_strength("ui_up") < 0.01)
	_check("lepas: bawah mati", Input.get_action_strength("ui_down") < 0.01)

	if _failures == 0:
		print("SEMUA TEST JOYSTICK LULUS")
	quit(_failures)


func _check(label: String, ok: bool) -> void:
	if ok:
		print("  OK  ", label)
	else:
		_failures += 1
		printerr("  GAGAL  ", label)
