extends Node

enum state {win, lose, escaped, outside, combat}

var enemy_world : enemy
var encounter : EnemyResource = null
var playerHaveAdvantage : bool = false


var attackMultiplier : float = 0.0
var defenseIncrease: float = 0.0

var actual_state : state = state.outside
