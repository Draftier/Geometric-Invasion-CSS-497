extends TestBase

var level_manager : Level_Manager
var tree

func find_level_manager() -> void:
	# Given a scene with one spawn event
	load_scene("res://scenes/Levels/level_manager_test.tscn")
	level_manager = runner.scene().find_child("Level_Manager", true, false)

func before() -> void:
	tree = get_tree()
	var placeholder := Node.new()
	placeholder.name = "TestLobby"
	tree.root.add_child(placeholder)
	tree.current_scene = placeholder

func before_test() -> void:
	await find_level_manager()

func test_null_spawn_events_and_out_of_bound_events() -> void:
	# Append a null spawn event
	level_manager.events.append(null)
	
	# Attempt to execute the null spawn event and check if spawn event is not executed
	assert_bool(level_manager.execute_event(level_manager.events.size()-1)).is_false()
	
	# Attempt to execute a nonexistent spawn event that is out of bounds
	assert_bool(level_manager.execute_event(9000)).is_false()
	
func test_boss_event_spawn() -> void:
	
	assert_object(level_manager).is_not_null()
	await await_millis(6000)
	
	var boss : basic_enemy = level_manager.enemies.get(level_manager.enemies.size()-1)
	assert_object(boss).is_not_null()
	assert_bool(boss.is_boss).is_true()
	
func test_spawn_event_timing() -> void:
	for i in level_manager.events:
		await level_manager.event_executing
		assert_float(level_manager.current_time).is_equal_approx(i.time_to_occur, 0.05)
	await await_idle_frame()

func test_loss_condition() -> void:
	var player_manager = level_manager.player_spawner
	await await_idle_frame()
	player_manager.request_take_damage(multiplayer.get_unique_id(), 3)
	
	assert_int(player_manager.players.get(1).lives).is_zero()
	assert_signal(player_manager).wait_until(1000).is_emitted("loss")
