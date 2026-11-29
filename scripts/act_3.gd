extends Node2D

@onready var main_layer: CanvasLayer = $Act3Main/CanvasLayer
@onready var flashback_6_layer: CanvasLayer = $FlashbackVI/CanvasLayer
@onready var hallway_layer: CanvasLayer = $Hallway/CanvasLayer
@onready var secret_room_layer: CanvasLayer = $SecretRoom/CanvasLayer
@onready var flashback_7_layer: CanvasLayer = $FlashbackVII/CanvasLayer

func hide_node(node, canvaslayer) -> void:
	node.visible = false
	canvaslayer.hide()

func show_node(node, canvaslayer) -> void:
	node.visible = true
	canvaslayer.show()

func change_background(path, receiver):
	var target = get_node(receiver)
	var tween = create_tween()
	tween.tween_property(target, "self_modulate", Color.BLACK, 0.5)
	await get_tree().create_timer(0.75).timeout
	target.texture = load(path)
	var tween1 = create_tween()
	tween1.tween_property(target, "self_modulate", Color.WHITE, 0.5)

func _ready() -> void:
	DialogueManager.initiate_dialogue("res://dialogues/act_3_part_1.json")
	DialogueManager.flashback_start.connect(_on_flashback_start)
	DialogueManager.flashback_end.connect(_on_flashback_end)
	DialogueManager.change_background.connect(change_background)
	InventoryUi.logbook_inspect.connect(inspect_logbook)
	InventoryUi.mask_inspect.connect(inspect_mask)
	DialogueManager.FadeIn.connect(_on_fade_in)
	DialogueManager.FadeOut.connect(_on_fade_out)
	
	# Connect to child signals
	$SecretRoom.perform.connect(_on_choice_perform)
	$SecretRoom.end.connect(_on_choice_end)
	$Act3Main.keyhole_clicked.connect(_on_keyhole_clicked)
	$Hallway/door.pressed.connect(_on_hallway_door_clicked)
	show_node($Act3Main, main_layer)

func _on_flashback_start(flashback_id) -> void:
	DialogueManager.flashback_transition = true
	InventoryUi.flashback_notification()
	InventoryUi.fade_out(1)
	await get_tree().create_timer(1).timeout
	
	if flashback_id == 6:
		# show flashback 6
		hide_node($Act3Main, main_layer)
		show_node($FlashbackVI, flashback_6_layer)
	elif flashback_id == 7:
		# show flashback 7
		hide_node($SecretRoom, secret_room_layer)
		show_node($FlashbackVII, flashback_7_layer)
	
	InventoryUi.fade_in(1)
	await get_tree().create_timer(1).timeout
	DialogueManager.flashback_transition = false

func _on_flashback_end(flashback_id) -> void:
	InventoryUi.flashback_notification("FLASHBACK FINISHED")
	DialogueManager.flashback_transition = true
	InventoryUi.fade_out(1)
	await get_tree().create_timer(1).timeout
	
	if flashback_id == 6:
		# hide flashback 6
		hide_node($FlashbackVI, flashback_6_layer)
		show_node($Act3Main, main_layer)
	elif flashback_id == 7:
		# hide flashback 7
		hide_node($FlashbackVII, flashback_7_layer)
		show_node($SecretRoom, secret_room_layer)
	
	InventoryUi.fade_in(1)
	await get_tree().create_timer(1).timeout
	DialogueManager.flashback_transition = false

var secret_entrance_unlocked: bool = false

func _on_keyhole_clicked() -> void:
	if secret_entrance_unlocked:
		load_hallway()
	if InventoryUi.using_item == "key":
		AudioManager.play_sfx("res://audio/Door Unlocking.wav")
		InventoryUi.empty_hand()
		print("Entrance Unlocked")
		InventoryUi.push_notification("??? Unlocked")
		secret_entrance_unlocked = true

var on_hallway: bool = false

func load_hallway():
	print("GOING TO HALLWAY")
	InventoryUi.fade_out(1)
	await get_tree().create_timer(1).timeout
	hide_node($Act3Main, main_layer)
	show_node($Hallway, hallway_layer)
	
	InventoryUi.fade_in(1)
	await get_tree().create_timer(1).timeout
	on_hallway = true

func _on_hallway_door_clicked():
	InventoryUi.fade_out(1)
	await get_tree().create_timer(1).timeout
	hide_node($Hallway, hallway_layer)
	show_node($SecretRoom, secret_room_layer)
	
	InventoryUi.fade_in(1)
	await get_tree().create_timer(1).timeout
	initiate_secret_room_scene()

func initiate_secret_room_scene():
	DialogueManager.initiate_dialogue("res://dialogues/act_3_part_2.json")

func inspect_logbook():
	print("inspect log")
	InventoryUi.close_inspect()
	DialogueManager.initiate_dialogue("res://dialogues/logbook.json")
	await DialogueManager.dialogue_end
	inspect_logbook_done()

func inspect_logbook_done():
	DialogueManager.initiate_dialogue("res://dialogues/act_3_part_2_afterI.json")
	await DialogueManager.dialogue_end
	obtain_mask()

func obtain_mask():
	InventoryUi.add_item($SecretRoom/CanvasLayer/mask, $SecretRoom/CanvasLayer/mask.item_id)
	
func inspect_mask():
	InventoryUi.close_inspect()
	$SecretRoom/CanvasLayer/choice.visible = true
	
func _on_choice_perform():
	$SecretRoom/CanvasLayer/choice.visible = false
	GameManager.ending_choice("perform")

func _on_choice_end():
	$SecretRoom/CanvasLayer/choice.visible = false
	GameManager.ending_choice("end")
	
func _on_fade_in():
	%ColorRect.color.a = 1.0
	
	var tween = create_tween()
	tween.tween_property(%ColorRect, "color:a", 0.0, 1.0)
	await tween.finished

func _on_fade_out():
	%ColorRect.color.a = 0.0
	
	var tween = create_tween()
	tween.tween_property(%ColorRect, "color:a", 1.0, 1.0)
	await tween.finished
