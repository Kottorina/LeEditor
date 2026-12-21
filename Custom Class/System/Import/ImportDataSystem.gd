extends EditorSystem
class_name ImportDataSystem

var is_auto_update : bool = true ## Не Трогать Пока Не Починишь Удаление

@export_group("System")
@export var main_editor : MainEditor
@export var import_ui_system : ImportUiSystem
@export var import_data_baker : ImportDataBaker

const F_Import : String = "Import"

var import_link_ar : Array[ImportLink]
var change_flag : bool 



func StartBake() -> void:
	if  ! main_editor:
		push_error("StartBake ERROR") 
		return
	if ! main_editor.main_router.LoadEditorSave.is_connected(StartLoadSave):
		main_editor.main_router.LoadEditorSave.connect(StartLoadSave)

func StartLoadSave() -> void:
	if  ! main_editor:
		push_error("StartBake ERROR") 
		return
	
	import_ui_system.ClearImportLink()
	import_link_ar.clear()
	main_editor.main_router.ClearImportLink.emit()
	
	change_flag = false
	LoadLinkAr()
	

func Import() -> void:
	
	if ! main_editor.GetActualEditorSave():
		push_error("GetActualEditorSave Is Null")
		return
	
	var file_dial = FileDialog.new()
	file_dial.use_native_dialog = true
	file_dial.access = FileDialog.ACCESS_FILESYSTEM
	file_dial.file_mode = FileDialog.FILE_MODE_OPEN_FILES
	file_dial.files_selected.connect(LoadFiles)
	file_dial.show()
	

func LoadLinkAr() -> void:
	if ! main_editor or ! import_ui_system:
		push_error("LoadLinkAr ERROR") 
		return
	
	var save_data = main_editor.GetActualEditorSave()
	var import_link_file = save_data.GetObjectFromId(
		EditorConst.TechCategoryInEditorSaveData,EditorConst.ImportLinkArrayLeFileId
		)
	
	if import_link_file is LeFile:
		if import_link_file.data != null:
			
			for import_link in import_link_file.data:
				import_link_ar.append(import_link)
				import_ui_system.NewImportLink(import_link)
		
				main_editor.main_router.AppendImportLink.emit(import_link)
		
	else:
		push_warning("link_file_ar Is Null")

func LoadFiles( files_path_ar : Array[String]) -> void:
	if ! import_ui_system or ! import_data_baker:
		push_error("LoadFiles ERROR") 
		return
	
	if ! files_path_ar.is_empty():
		change_flag = true
	
	for path in files_path_ar:
		
		var duplicate_flag := false
		for import_link in import_link_ar:
			if import_link.real_system_path == path:
				duplicate_flag = true
		if duplicate_flag:
			continue
		
		var group := import_data_baker.GetGroup(path)
		if group != EditorConst.EnumImportFileGroup.Nothing:
			var import_link := ImportLink.new()
			
			import_link.real_system_path = path
			import_link.group = group
			import_link.name_obj = path.get_file()
			
			var import_system := GetImportLeFileSystem()
			var le_file := LeFile.new()
			le_file.metadata = import_link.real_system_path
			le_file.data = import_data_baker.GetConverData(import_link.real_system_path)
			var id := import_system.AddObjInArray(
				ImportConst.ImportDir,le_file
				)
			if id == LeFileSystem.NullId:
				push_warning("id Is Null")
				return
			
			var le_path_to_file := LePathFile.new()
			le_path_to_file.data_key = ImportConst.ImportDir
			le_path_to_file.file_id = id
			
			import_link.editor_path = le_path_to_file 

			import_link_ar.append(import_link)
			
			import_ui_system.NewImportLink(import_link)
	
			main_editor.main_router.AppendImportLink.emit(import_link)

func DelImportLink(import_link : ImportLink) -> void:
	if import_link_ar.has(import_link):
		import_link_ar.erase(import_link)
		change_flag = true
	
	main_editor.main_router.EraseImportLink.emit(import_link)
	
	if ! import_link.editor_path:
		push_error("import_link.editor_path Is Null")
		return
	
	var import_system := GetImportLeFileSystem()
	import_system.DelItemFromId(
				import_link.editor_path.data_key,
				import_link.editor_path.file_id
				)

var save_import_le_file_system : LeFileSystem
func GetImportLeFileSystem() -> LeFileSystem:
	if ! main_editor:
		push_error("GetImportLeFileSystem ERROR")
		return save_import_le_file_system
	
	if save_import_le_file_system:
		return save_import_le_file_system
	
	var import_func := ImportConst.new()
	var load_path = import_func.GetImportPath(main_editor.GetActulaSavePath())
	if ResourceLoader.exists(load_path):
		var load_data = load(load_path)
		if load_data is LeFileSystem:
			save_import_le_file_system = load_data
		else:
			push_error("ImportDataSystem: load_data Is Not LeFileSystem")
	else:
		save_import_le_file_system = LeFileSystem.new()
		#save_import_le_file_system.resource_name = save_name
		save_import_le_file_system.resource_path = load_path
	
	return save_import_le_file_system

func Save() -> void:
	
	if ! main_editor or ! import_data_baker:
		push_error("ImportDataSystem: Save ERROR") 
		return
	
	if change_flag == false:
		return
	change_flag = false
	
	var import_system := GetImportLeFileSystem()
	
	if import_system.resource_path != main_editor.GetActulaSavePath():
		var error := ResourceSaver.save(import_system)
		match error:
			Error.OK:
				print("_Import Data Save")
			_:
				push_error("Impory Save ERROR: ",error, "Save path: ", import_system.resource_path)
	
	## Сохранение Метадаты 
	var save_data = main_editor.GetActualEditorSave()
	if ! save_data:
		push_error("save_data Is Null")
		return
	var import_metadata := LeFile.new()
	import_metadata.data = import_link_ar
	save_data.AddObjInArray(
		EditorConst.TechCategoryInEditorSaveData,
		import_metadata,
		EditorConst.ImportLinkArrayLeFileId,
		true
		)
