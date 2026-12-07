extends Control


func _on_new_run_pressed() -> void:
	RunState.begin_new_run()
	SceneManager.open_train_builder()
