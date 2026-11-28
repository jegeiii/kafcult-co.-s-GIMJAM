extends Node2D

func _ready() -> void:
	DialogueManager.initiate_dialogue("res://dialogues/act_4_complete.json")
	DialogueManager.DarkScreen.connect(_on_dark_screen)
	DialogueManager.LoadSecretRoom.connect(_on_load_secret_room)

func fade_in() -> void:
	%ColorRect.color.a = 1.0
	
	var tween = create_tween()
	tween.tween_property(%ColorRect, "color:a", 0.0, 1.0)
	await tween.finished

func fade_out() -> void:
	%ColorRect.color.a = 0.0
	
	var tween = create_tween()
	tween.tween_property(%ColorRect, "color:a", 1.0, 1.0)
	await tween.finished
	
func _on_dark_screen() -> void:
	await fade_out()
	$CanvasLayer/ColorRect.visible = true

func _on_load_secret_room():
	await fade_out()
	%SceneBackground.texture = load("res://graphics/secret_room.png")
	await fade_in()
