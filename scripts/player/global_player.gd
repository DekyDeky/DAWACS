extends Node

enum Exit {up, down, left, right}

var player_max_hp_base : float = 10.0
var player_max_hp : float = 20.0
var player_current_hp : float = 20.0

var player_current_defense : float = 1.0
var player_damage_range : Array[float] = [5.0, 8.0]

var last_exit : Exit
var last_x : float
var last_y : float


var player_level : int = 1
var player_exp : float = 0.0
var player_base_xp_level : float = 10.0
var player_next_level : float = 10
