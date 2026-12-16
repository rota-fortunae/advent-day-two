extends Node

const icicles_scene = preload("res://pipes.tscn")
#loading our icicles scene so we can make copies of it

const SPACING = 200
#how far apart each pair of icicles is

const SPAWN_AHEAD = 300.0
#how far in front of santa we create icicles

const GAP_Y_MIN = 0.0
const GAP_Y_MAX = 30.0
var score = 0 #NEW
var game_over = false #NEW
var can_restart = false #NEW


@onready var score_label = $UI/ScoreLabel #NEW
@onready var message_label = $UI/MessageLabel #NEW

func _ready() -> void: #NEW
	player.died.connect(_on_player_died)
	#whenever the player emits "died", run the function at the bottom of this script

#the lowest and highest the centre of the gap can be.
#(the playable area is from y=64 to y=576, our gap is 220 tall,
#and i left a 30px margin so the gap never touches the floor or ceiling)

var next_icicle_x = 300.0
#where the very first pair goes

var icicle_list = []
#all the icicles that currently exist, oldest first

@onready var player = $CharacterBody2D

func _process(delta: float) -> void:

	#keep creating icicles until we've got enough in front of santa
	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	#delete the oldest icicles once they're way behind santa.
	#(they're stored oldest first, so we only ever need to check the first one!)
	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()

func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored) #NEW
	#randf_range picks a random decimal number between the two we give it
	add_child(icicles)
	icicle_list.append(icicles)
	
func _on_scored() -> void: #NEW

	score += 1
	score_label.text = "score: "+str(score)

func _on_player_died() -> void: #NEW
	game_over = true
	$UI/ScoreLabel.visible = false
	message_label.text = "oh no, santa is not impressed :(\nrestart game to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	#"await" pauses this function for half a second so you can't instantly restart
	#by accident while you're still spamming the jump button
	can_restart = true
