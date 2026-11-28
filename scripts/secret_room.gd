extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

signal perform()
signal end()

func _on_perform_pressed() -> void:
	perform.emit()


func _on_end_pressed() -> void:
	end.emit()
