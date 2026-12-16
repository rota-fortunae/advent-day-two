extends Node2D

signal scored
#this one tells the main scene "santa made it through the gap!"
func _on_body_entered(body: Node2D) -> void:

	if body is CharacterBody2D:
		scored.emit()


func _on_score_area_body_entered(body: Node2D) -> void:
	pass # Replace with function body.


func _on_score_area_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:

	if body is CharacterBody2D:
		scored.emit()
