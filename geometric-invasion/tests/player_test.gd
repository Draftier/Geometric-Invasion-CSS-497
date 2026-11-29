extends TestBase

var player : Player
var player_spawner
var level_manager : Level_Manager


func before() -> void:
	
	var tree := get_tree()
	var placeholder := Node.new()
	placeholder.name = "TestLobby"
	tree.root.add_child(placeholder)
	tree.current_scene = placeholder

func before_test() -> void:
	monitor_signals(NetworkManager, false)

func test_focus_mode() -> void:
	load_scene("res://scenes/Levels/misc_test.tscn")
	level_manager = runner.find_child("Level_Manager")
	player = level_manager.player_spawner.players.get(1)

	runner.simulate_action_press("slow")
	await runner.await_input_processed()
	await runner.simulate_frames(1)
	
	assert_object(player).is_not_null()
	
	assert_bool(player.is_focus_mode).is_true()
	
	runner.simulate_action_release("slow")
	await runner.await_input_processed()
	await runner.simulate_frames(1)
	
	assert_bool(player.is_focus_mode).is_false()

func test_player_shooting() -> void:
	load_scene("res://scenes/Levels/misc_test.tscn")
	level_manager = runner.find_child("Level_Manager")
	player = level_manager.player_spawner.players.get(1)
	
	runner.simulate_action_press("shoot")
	await runner.await_input_processed()
	await runner.simulate_frames(1)
	
	assert_object(player).is_not_null()
	
	assert_int(player.guns.get(0).times_shot).is_equal(player.guns.get(1).times_shot)
	
func test_player_ability_bind() -> void:
	load_scene("res://scenes/Levels/misc_test.tscn")
	level_manager = runner.find_child("Level_Manager")
	player = level_manager.player_spawner.players.get(1)
	
	runner.simulate_action_press("ability")
	await runner.await_input_processed()
	await runner.simulate_frames(1)
	
	assert_object(player).is_not_null()
	
	assert_bool(player.ability.is_active).is_true()
