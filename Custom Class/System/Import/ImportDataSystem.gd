extends EditorSystem
class_name ImportDataSystem

@export_group("System")
@export var main_editor : MainEditor
@export var import_ui_system : ImportUiSystem
@export var import_data_baker : ImportDataBaker

const F_Import : String = "Import"

var import_link_ar : Array[ImportLink]
var change_flag : bool 

const ImportDir := "import"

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
			
			import_link_ar.append(import_link)
			
			import_ui_system.NewImportLink(import_link)
	
			main_editor.main_router.AppendImportLink.emit(import_link)

func DelImportLink(import_link : ImportLink) -> void:
	if import_link_ar.has(import_link):
		import_link_ar.erase(import_link)
		change_flag = true
	
	main_editor.main_router.EraseImportLink.emit(import_link)

func Save() -> void:
	
	if ! main_editor or ! import_data_baker:
		push_error("ImportDataSystem: Save ERROR") 
		return
	
	if change_flag == false:
		return
	change_flag = false
	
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
	
	var save_path = main_editor.GetActulaSavePath()
	if ! save_path:
		push_error("ImportDataSystem: save_path Is Null")
		return
	
	var save_name := UiEditorConst.FileImport + save_path.get_file()
	save_path = save_path.get_base_dir() + UiEditorConst.UiSplitChar + save_name
	
	var import_le_file_system : LeFileSystem
	
	if ResourceLoader.exists(save_path):
		var load_data = load(save_path)
		if load_data is LeFileSystem:
			import_le_file_system = load_data
		else:
			push_error("ImportDataSystem: load_data Is Not LeFileSystem")
			return
	else:
		import_le_file_system = LeFileSystem.new()
		import_le_file_system.resource_name = save_name
	
	var import_files : Array
	import_files = import_le_file_system.FindFile(LeFile,ImportDir)
	
	var new_import_files : Array[LeFile]
	for import_link in import_link_ar:
		
		var import_le_file : LeFile
		
		for le_file in import_files:
			if le_file is LeFile: 
				if le_file.metadata == import_link.real_system_path:
					le_file.data = import_data_baker.GetConverData(import_link.real_system_path)
					import_le_file = le_file
					break
		
		if ! import_le_file:
			var le_file := LeFile.new()
			le_file.metadata = import_link.real_system_path
			le_file.data = import_data_baker.GetConverData(import_link.real_system_path)
			import_le_file = le_file
		
		new_import_files.append(import_le_file)
	
	
	import_le_file_system.ClearCategory(ImportDir)
	for le_file in new_import_files:
		import_le_file_system.AddObjInArray(ImportDir,le_file)
	
	if save_path != main_editor.GetActulaSavePath():
		var error := ResourceSaver.save(import_le_file_system, save_path)
		match error:
			Error.OK:
				print("_Import Data Save")
			_:
				push_error("Impory Save ERROR: ",error, "Save path: ", save_path)
