extends EditorSystem
class_name ExportSave 

@export_group("System")
@export var main_editor : MainEditor
@export var main_router : MainRouter

func SaveExportData( export_le_file_system : LeFileSystem ) -> void:
	
	if ! main_editor or ! main_router:
		push_error("Export ERROR")
		return 
	
	var save_path = main_editor.GetActulaSavePath()
	if ! save_path:
		push_error("save_path Is Null")
		return
	
	var save_name := UiEditorConst.FileExport + save_path.get_file()
	save_path = save_path.get_base_dir() + UiEditorConst.UiSplitChar + save_name
	
	export_le_file_system.resource_name = save_name
	
	if save_path != main_editor.GetActulaSavePath():
		
		var error := ResourceSaver.save(export_le_file_system, save_path)
		match error:
			Error.OK:
				main_router.console.NewMessage("Export Success")
			_:
				var error_str := str("Export Save ERROR: ",error, "Save path: ", save_path)
				main_router.console.NewMessage(error_str)
				push_error(error_str)
