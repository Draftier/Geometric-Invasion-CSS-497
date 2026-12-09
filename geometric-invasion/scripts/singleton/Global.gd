extends Node

var player : PackedScene = load("res://scenes/Player/player_default_shooting_style.tscn")
var ability : PackedScene = load("res://scenes/Ability/ability_laser.tscn")

#var selected_level 
var current_enemy_id = 0

var player_abilities = {}
var player_shooting_styles = {}
