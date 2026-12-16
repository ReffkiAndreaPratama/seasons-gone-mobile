extends Control
## Touch controls for the Android build of Seasons Gone.
##
## Adds a virtual joystick for movement plus buttons for planting, harvesting
## and opening the pause menu. All of them reuse the existing game logic, so
## the desktop version keeps working unchanged.

@export var player: Node2D
@export var tile_map: TileMap
@export var pause_menu: Control

@onready var joystick: Control = $Joystick


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Hide the on-screen controls on desktop builds: keyboard and mouse are
	# more precise there. Pass "--mobile-ui" as a user argument to preview
	# the touch layout on desktop.
	var force_mobile_ui: bool = OS.get_cmdline_user_args().has("--mobile-ui") or OS.get_environment("MOBILE_UI") == "1"
	if not force_mobile_ui and not DisplayServer.is_touchscreen_available() and not OS.has_feature("mobile"):
		visible = false
	else:
		_apply_safe_area()


## Geser kontrol agar tidak tertutup notch / sudut membulat layar Android.
func _apply_safe_area() -> void:
	if not OS.has_feature("mobile") and not DisplayServer.is_touchscreen_available():
		return
	var window_size: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	if window_size.x <= 0 or window_size.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		return
	var logical: Vector2 = get_viewport_rect().size
	var scale: Vector2 = logical / Vector2(window_size)
	var left: float = safe.position.x * scale.x
	var right: float = (window_size.x - safe.position.x - safe.size.x) * scale.x
	var top: float = safe.position.y * scale.y
	var bottom: float = (window_size.y - safe.position.y - safe.size.y) * scale.y
	if left + right + top + bottom <= 0.0:
		return

	var joy: Control = $Joystick
	joy.offset_left += left
	joy.offset_right += left
	joy.offset_top -= bottom
	joy.offset_bottom -= bottom

	var pause_button: Control = $PauseButton
	pause_button.offset_left += left
	pause_button.offset_right += left
	pause_button.offset_top += top
	pause_button.offset_bottom += top

	for button in [$HarvestButton, $PlantButton]:
		var action_button: Control = button
		action_button.offset_left -= right
		action_button.offset_right -= right
		action_button.offset_top -= bottom
		action_button.offset_bottom -= bottom


func _on_plant_pressed() -> void:
	if player == null or tile_map == null:
		return
	var coords: Vector2i = _selector_or_player_tile()
	tile_map.add_crop(coords, player.selected_crop)
	SoundHandler.play_sound(0)


func _on_harvest_pressed() -> void:
	if player == null or tile_map == null:
		return
	var coords: Vector2i = tile_map.local_to_map(player.global_position)
	# If nothing grows under the farmer, fall back to the last selected tile.
	if tile_map.get_crop(coords) == null and tile_map.has_valid_selector():
		var selected: Vector2i = tile_map.get_selector_pos()
		if tile_map.get_crop(selected) != null:
			coords = selected
	tile_map.remove_crop(coords)
	SoundHandler.play_sound(1)


func _on_pause_pressed() -> void:
	joystick.cancel()
	if pause_menu != null:
		pause_menu.OpenMenu()


func _selector_or_player_tile() -> Vector2i:
	if tile_map.has_valid_selector():
		return tile_map.get_selector_pos()
	return tile_map.local_to_map(player.global_position)
