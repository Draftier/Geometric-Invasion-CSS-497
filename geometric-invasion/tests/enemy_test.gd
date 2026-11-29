extends TestBase

var tree : SceneTree
var level_manager : Level_Manager

func find_level_manager() -> void:
	load_scene("res://scenes/Levels/misc_test.tscn")
	level_manager = runner.scene().find_child("Level_Manager", true, false)

func before() -> void:
	tree = get_tree()
	var placeholder := Node.new()
	placeholder.name = "TestLobby"
	tree.root.add_child(placeholder)
	tree.current_scene = placeholder

func before_test() -> void:
	await find_level_manager()

func test_editor_movement_assignment() -> void:
	var expected = preload("res://test_movement.tres")
	assert_object(level_manager).is_not_null()
	
	await await_millis(4000)
	var enemy : basic_enemy = level_manager.enemies.get(0)
	
	assert_object(expected).is_same(enemy.movement_events)

func test_null_movement_event() -> void:
	level_manager.events.get(0).spawns.get(0).enemy_movement_pattern.movement_array[0] = null

	await await_millis(4000)
	var enemy : basic_enemy = level_manager.enemies.get(0)
	
	assert_bool(enemy.null_movement_detected).is_true()

func test_attack_pattern() -> void:
	var attack_data : EnemyAttackData = load("res://circle_15_0_1.tres")
	
	level_manager.events.get(0).spawns.get(0).enemy_attack_pattern.append(attack_data)
	
	await await_millis(4000)
	var enemy : basic_enemy = level_manager.enemies.get(0)
	var enemy_event = enemy.attack_events.get(0)
	
	assert_float(enemy_event.change_in_angle).is_equal(attack_data.change_in_angle)
	assert_float(enemy_event.angular_spread).is_equal(attack_data.angular_spread)
	assert_float(enemy_event.bullet_speed).is_equal(attack_data.bullet_speed)
	assert_float(enemy_event.fire_rate).is_equal(attack_data.fire_rate)
	assert_float(enemy_event.initial_theta).is_equal(attack_data.initial_theta)
	
	assert_int(enemy_event.num_spawn_points).is_equal(attack_data.num_spawn_points)
	assert_int(enemy_event.max_times_to_fire).is_equal(attack_data.max_times_to_fire)
	assert_int(enemy_event.max_times_to_rotate).is_equal(attack_data.max_times_to_rotate)
	
	assert_bool(enemy_event.is_rotate).is_equal(attack_data.is_rotate)
	assert_bool(enemy_event.is_homing).is_equal(attack_data.is_homing)
