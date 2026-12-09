extends Node

enum Exit {up, down, left, right}

var player_max_hp : float = 20.0
var player_current_hp : float = 20.0
var player_current_defense : float = 1.0
var player_damage : float = 5.0
var last_exit : Exit
var last_x : float
var last_y : float
