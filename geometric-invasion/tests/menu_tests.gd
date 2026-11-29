extends TestBase

var tree : SceneTree

func before() -> void:
	tree = get_tree()
	var placeholder := Node.new()
	placeholder.name = "TestLobby"
	tree.root.add_child(placeholder)
	tree.current_scene = placeholder

func before_test() -> void:
	monitor_signals(tree)

func current_scene_id(tree : SceneTree) -> int:
	return tree.current_scene.get_instance_id()

func click_button(scene_path : String, button_name : String) -> void:
	load_scene(scene_path)
	
	await runner.simulate_frames(200)
	
	var button : Button = find_node(button_name)
	
	assert_object(button).is_not_null()
	
	var button_center = button.get_global_transform_with_canvas() * (button.size / 2.0)
	var scene_tree : SceneTree = button.get_tree()
	var previous_scene_id = current_scene_id(button.get_tree())
	
	runner.set_mouse_position(button_center)
	runner.simulate_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	await runner.await_input_processed()


func test_singleplayer_button() -> void:
	await click_button("res://scenes/UI/main_menu.tscn","Singleplayer")
	
	await assert_signal(tree).wait_until(4000).is_emitted("scene_changed")
	
	var changed_path
	if tree.current_scene != null:
		changed_path = tree.current_scene.scene_file_path
	else:
		changed_path = ""
	
	assert_str(changed_path).is_equal("res://scenes/UI/level_selection.tscn")
	
func test_level_selection_singleplayer() -> void:
	await click_button("res://scenes/UI/level_selection.tscn","level 1Button")

	await assert_signal(tree).wait_until(4000).is_emitted("scene_changed")
	
	var changed_path
	if tree.current_scene != null:
		changed_path = tree.current_scene.scene_file_path
	else:
		changed_path = ""
	
	assert_str(changed_path).is_equal("res://scenes/UI/player_customization_menu.tscn")

func test_controls_button() -> void:
	await click_button("res://scenes/UI/main_menu.tscn","ControlsButton")

	await assert_signal(tree).wait_until(4000).is_emitted("scene_changed")
	
	var changed_path
	if tree.current_scene != null:
		changed_path = tree.current_scene.scene_file_path
	else:
		changed_path = ""
	
	assert_str(changed_path).is_equal("res://scenes/UI/controls_menu.tscn")

func test_main_menu_multiplayer_button() -> void:
	await click_button("res://scenes/UI/main_menu.tscn","Multiplayer")

	await assert_signal(tree).wait_until(4000).is_emitted("scene_changed")
	
	var changed_path
	if tree.current_scene != null:
		changed_path = tree.current_scene.scene_file_path
	else:
		changed_path = ""
	
	assert_str(changed_path).is_equal("res://scenes/UI/multiplayer_choice_menu.tscn")

func test_main_menu_settings_button() -> void:
	await click_button("res://scenes/UI/main_menu.tscn","SettingsButton")

	await assert_signal(tree).wait_until(4000).is_emitted("scene_changed")
	
	var changed_path
	if tree.current_scene != null:
		changed_path = tree.current_scene.scene_file_path
	else:
		changed_path = ""
	
	assert_str(changed_path).is_equal("res://scenes/UI/settings_menu.tscn")

func test_host_button() -> void:
	load_scene("res://scenes/UI/multiplayer_choice_menu.tscn")
	
	await runner.simulate_frames(200)
	
	var line_edit : LineEdit = find_node("ServerNameInput")
	line_edit.text = "Test"
	var button : Button = find_node("HostButton")
	
	assert_object(button).is_not_null()
	
	var button_center = button.get_global_transform_with_canvas() * (button.size / 2.0)
	var scene_tree : SceneTree = button.get_tree()
	var previous_scene_id = current_scene_id(button.get_tree())
	
	runner.set_mouse_position(button_center)
	runner.simulate_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	await runner.await_input_processed()
	
	await click_button("res://scenes/UI/level_selection.tscn", "level 1Button")
	
	var changed_path
	if tree.current_scene != null:
		changed_path = tree.current_scene.scene_file_path
	else:
		changed_path = ""
	
	assert_str(changed_path).is_equal("res://scenes/UI/multiplayer_lobby_menu.tscn")
	assert_bool(NetworkManager.is_solo).is_false()
	assert_bool(multiplayer.is_server()).is_true()


func test_join_button() -> void:
	load_scene("res://scenes/UI/multiplayer_choice_menu.tscn")
	
	await runner.simulate_frames(200)
	
	var line_edit : LineEdit = find_node("IpInput")
	line_edit.text = "127.0.0.1"
	var button : Button = find_node("JoinByIp")
	
	assert_object(button).is_not_null()
	
	var button_center = button.get_global_transform_with_canvas() * (button.size / 2.0)
	var scene_tree : SceneTree = button.get_tree()
	var previous_scene_id = current_scene_id(button.get_tree())
	
	runner.set_mouse_position(button_center)
	runner.simulate_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	await runner.await_input_processed()
	
	var changed_path
	if tree.current_scene != null:
		changed_path = tree.current_scene.scene_file_path
	else:
		changed_path = ""
	
	assert_str(changed_path).is_equal("res://scenes/UI/multiplayer_lobby_menu.tscn")
	assert_bool(NetworkManager.is_solo).is_false()
	assert_int(multiplayer.multiplayer_peer.get_unique_id()).is_not_equal(1)

func test_settings_toggles() -> void:
	load_scene("res://scenes/UI/settings_menu.tscn")
	
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	
	var display_button : OptionButton = find_node("DisplayMode")
	display_button.select(1)
	
	assert_int(DisplayServer.window_get_mode()).is_equal(3)
	
	var fps_button : OptionButton = find_node("FpsSettingDropDown")
	fps_button.select(1)
	fps_button.item_selected.emit(1)
	
	assert_bool(Overlay.is_fps_overlay_enabled).is_true()

func test_player_selection_dropdowns() -> void:
	load_scene("res://scenes/UI/player_customization_menu.tscn")

	var shoot_style_button : OptionButton = find_node("ShootOptions")
	var ability_style_button : OptionButton = find_node("AbilityOptions")
	
	shoot_style_button.select(1)
	shoot_style_button.item_selected.emit(1)
	
	assert_str(Global.player.resource_path).is_equal("res://scenes/Player/player_shooting_style_two.tscn")
	
	ability_style_button.select(1)
	ability_style_button.item_selected.emit(1)
	
	assert_str(Global.ability.resource_path).is_equal("res://scenes/Ability/shield_ability.tscn")
