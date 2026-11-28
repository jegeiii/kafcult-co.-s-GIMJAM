extends Button

func _ready():
	InventoryUi.toggle_inventory(false)
	pass

func _on_pressed():
	GameManager.change_act_to(1)
	$Timer.start()
	
func _on_timer_timeout() -> void:
	
	InventoryUi.toggle_inventory(true)
