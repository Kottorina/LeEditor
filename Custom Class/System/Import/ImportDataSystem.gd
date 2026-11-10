extends EditorSystem
class_name ImportDataSystem

@export_group("System")
@export var main_editor : MainEditor
@export var import_ui_system : ImportUiSystem
@export var import_data_baker : ImportDataBaker

const F_Import : String = "Import"

var import_link_ar : Array[ImportLink]
var change_flag : bool 

func StartLoadSave() -> void:
	if  ! main_editor:
		push_error("StartBake ERROR") 
		return
	
	change_flag = false
	
	LoadLinkAr()
	if ! main_editor.LoadEditorSave.is_connected(LoadLinkAr):
		main_editor.LoadEditorSave.connect(LoadLinkAr)
	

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
	
	if import_link_file is LeImportFile:
		for import_link in import_link_file.import_link_ar:
			
			import_link_ar.append(import_link)
			
			import_ui_system.NewImportLink(import_link)
	
	else:
		push_warning("link_file_ar Is Null")

func LoadFiles( files_path_ar : Array[String]) -> void:
	
	if ! import_ui_system or ! import_data_baker:
		push_error("LoadFiles ERROR") 
		return
	
	if ! files_path_ar.is_empty():
		change_flag = true
	
	for path in files_path_ar:
		if import_data_baker.IsValidLink(path) == true:
			var import_link := ImportLink.new()
			
			import_link.real_system_path = path
			import_link.name_obj = path.get_file()
			
			import_link_ar.append(import_link)
			
			import_ui_system.NewImportLink(import_link)

func DelImportLink(import_link : ImportLink) -> void:
	if import_link_ar.has(import_link):
		import_link_ar.erase(import_link)
		change_flag = true

func Save() -> void:
	
	var save_path = main_editor.GetActulaSavePath()
	if ! save_path:
		push_error("save_path Is Null")
		return
	
	var save_name := UiEditorConst.FileImport + save_path.get_file()
	save_path = save_path.get_base_dir() + UiEditorConst.UiSplitChar + save_name
	
	var load_data = load(save_path)
	if ! load_data:
		load_data = LeFileSystem.new()
		load_data.resource_name = save_name
	
	#export_le_file_system.resource_name = save_name
	
	print(save_name)
	
	#if save_path != main_editor.GetActulaSavePath():
