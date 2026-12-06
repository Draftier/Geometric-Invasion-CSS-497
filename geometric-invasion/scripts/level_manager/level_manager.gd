class_name Level_Manager
extends Node

@onready var enemy_node = $Enemies
@onready var player_spawner = $Spawner
@onready var result_menu = $ResultMenu
@onready var pause_menu = $PauseMenu


# Variables to set after scene, spawners, events, and time to complete level
@export var end_change_scene : PackedScene
@export var spawners : Array[Node]
@export var events : Array[Spawn_Event]
@export var level_time : float

# Temp variables for playtest to track enemies on screen
var num_enemies
@export var enemies = {}
@export var power_up_charge : PackedScene
@export var boss_spawn_event : Spawn_Event

@export var ability_pickup_drop_chance : float = 0.1

signal victory
signal event_executing


# Utilized to index the event array
var event_index = 0
# Utilize to track the current time
var current_time

var current_enemy_id = 0
var current_power_up_id = 0


func _ready() -> void:	
	## Connect enemy death signals
	#for i in enemies:
		#i.connect("death", _on_enemy_death)
	
	## Temporarily count the number of enemies
	#num_enemies = enemies.size()
	#print(enemies.size())	
	player_spawner.loss.connect(_on_player_loss)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	
	if !$LevelTimer.timeout.is_connected(_on_level_timer_timeout):
		$LevelTimer.timeout.connect(_on_level_timer_timeout)
	
	#Store the time in the timer
	$LevelTimer.wait_time = level_time
	
	# Initialize current time
	current_time = (($LevelTimer.get_time_left() - $LevelTimer.wait_time) * -1)
	
	# Sort the events by the time they occur
	events.sort_custom(sort_events_ascending)
	
	# Start the timer
	$LevelTimer.start()
	
func _process(_delta: float) -> void:
	# Calculate the current time every frame
	current_time = (($LevelTimer.time_left - $LevelTimer.wait_time) * -1)
	
	# Iterate and execute events through the events every frame
	# This means events that have the same time will be executed within the same frame
	if(events.size() - event_index > 0 and events.size() != 0):
		## Loop through events
		if events[event_index].time_to_occur <= current_time:
			print("Current_time: ", current_time)
			
			if multiplayer.is_server():
				execute_event.rpc(event_index)
			#execute_event(events[event_index])
			event_index += 1
		
		
	
	$Label.text = "Time left: " + str($LevelTimer.time_left as int)
	# Debug to print out framerate
	# TODO change to logging system in future
	# print(Engine.get_frames_per_second())
	
	# Lazy way to initiate victory scene (Temporary)
	#if num_enemies == 0:
		#victory.emit()
	

# At end of level change scene
func _on_level_timer_timeout() -> void:
	#print("TIMEOUT on peer ", multiplayer.get_unique_id())
	if !multiplayer.is_server():
		return
	spawn_boss.rpc()
	#victory.emit()
	

# Function to execute an event
@rpc("authority", "call_local", "reliable")
func execute_event(event_index : int) -> bool:
	event_executing.emit()
	if event_index >= events.size():
		return false
	
	var event = events[event_index]
	
	if event == null:
		return false
	
	for spawn_data in event.spawns:
		print(
			"Peer: ", multiplayer.get_unique_id(),
			" | Event: ", event_index,
			" | Attack count: ", spawn_data.enemy_attack_pattern.size()
		)
	for i in spawners:
		if i.id == event.spawner:
			i.execute_spawn_event(event)

	return true

	
# To use custom sort to sort events I create a custom callable
func sort_events_ascending(a : Spawn_Event, b : Spawn_Event) -> bool:
	if a != null and b != null:
		if a.time_to_occur < b.time_to_occur:
			return true
	return false

func _on_enemy_death() -> void:
	num_enemies -= 1
	# print(num_enemies)

func request_take_damage(id : int, damage : float, shooter_id : int) -> void:
	if !multiplayer.is_server():
		return
	
	#var enemy = enemies[id]
	var enemy = enemies.get(id)
	
	if !is_instance_valid(enemy):
		return
	
	if enemy.is_dead or enemy.is_queued_for_deletion():
		return
	
	enemy.take_damage(damage, shooter_id)
	

	
func on_enemy_hit_reported(id : int, damage : float, shooter_id : int) -> void:
	if multiplayer.is_server():
		request_take_damage(id, damage, shooter_id)
	#else:
		#request_take_damage.rpc_id(1, id, damage)

func on_enemy_death(id : int, shooter_id : int) -> void:
	if !multiplayer.is_server():
		return
	
	if shooter_id != -1:
		#var player : Player = player_spawner.players.get(shooter_id)
		#player.score += 10
		player_spawner.add_score_to_player(shooter_id, 10)
		#print(player)
	
	remove_enemy.rpc(id)
	
@rpc("authority", "call_local", "reliable")
func remove_enemy(id : int) -> void:
	
	print("enemy removed")
	var enemy = enemies.get(id)
	if is_instance_valid(enemy):
		print("Enemy with id: " + str(enemy.id) + " removed from dictionary")
		
		if multiplayer.is_server():
			# Roll the dice for spawning a ability pickup
			if randf() < ability_pickup_drop_chance:
				#spawn_pickup(enemy.position)
				prepare_pickup(enemy.position)
				pass
		
		enemies.erase(id)
		#AudioManager.play_spatial_sound(preload("res://assets/audio/sfx/enemy/Boom4.ogg"), enemy.position)
		#
		#enemy.animated_sprite_2d.play("explosion")
		#await enemy.animated_sprite_2d.animation_finished
		
		var is_boss : bool = enemy.is_boss
		
		enemy.queue_free()
		
		if is_boss == true:
			if !multiplayer.is_server():
				return
			else:
				set_game_state_to_victory.rpc()


@rpc("authority", "call_local", "reliable")
func spawn_pickup(id : int, position : Vector2) -> void:
	var power_up = power_up_charge.instantiate()
	power_up.position = position
	
	power_up.id = id
	power_up.name = "power_up_" + str(power_up.id)
	
	
	get_parent().call_deferred("add_child", power_up)

@rpc("authority", "call_local", "reliable")
func set_game_state_to_loss() -> void:
	if multiplayer.is_server() || NetworkManager.is_solo:
		result_menu.show_loss_menu.rpc()
		result_menu.pause_game.rpc()
		pause_menu.can_pause = false
	
	#get_tree().quit()

@rpc("authority", "call_local", "reliable")
func set_game_state_to_victory() -> void:
	if multiplayer.is_server() || NetworkManager.is_solo:
		result_menu.show_victory_menu.rpc()
		result_menu.pause_game.rpc()
		pause_menu.can_pause = false

func prepare_pickup(position : Vector2) -> void:
	if !multiplayer.is_server():
		return
		
	var id = current_power_up_id
	current_power_up_id += 1
	
	spawn_pickup.rpc(id, position)

func on_enemy_ready(enemy : basic_enemy) -> void:
	enemies[enemy.id] = enemy


func _on_player_loss() -> void:
	if !multiplayer.is_server():
		return
	set_game_state_to_loss.rpc()

@rpc("authority", "call_local", "reliable")
func spawn_boss() -> void:
	print("Boss Spawning")
	$LevelTimer.stop()
	
	for i in spawners:
		if i.id == boss_spawn_event.spawner:
			i.execute_spawn_event(boss_spawn_event)

func _on_tree_exiting() -> void:
	NetworkManager.display_id = 1

func _on_server_disconnected() -> void:
	self.set_process(false)
