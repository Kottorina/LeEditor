extends Node

@export_group("System")
@export var main_editor : MainEditor
@export var export_data_system : ExportDataSystem
@export var import_data_system : ImportDataSystem

func _input(event: InputEvent) -> void:
	if ! main_editor or ! export_data_system or ! import_data_system:
		push_error("_input ERROR")
		return
	
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_S and event.ctrl_pressed:
			main_editor.SaveCurrentEditorData()
		
		elif event.keycode == KEY_E and event.ctrl_pressed:
			export_data_system.Export()

		elif event.keycode == KEY_I and event.ctrl_pressed:
			print("!")
			import_data_system.Import()
