extends EditorSystem
class_name ImportDataSystem

@export_group("System")
@export var main_editor : MainEditor
@export var import_ui_system : ImportUiSystem

const F_Import : String = "Import"

var link_import_ar : Array[ImportLink]

func StartBake() -> void:
	if  ! main_editor:
		push_error("StartBake ERROR") 
		return
	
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
			
			link_import_ar.append(import_link)
			
			import_ui_system.NewImportLink(import_link)
	
	else:
		push_warning("link_file_ar Is Null")

func LoadFiles( files_path_ar : Array[String]) -> void:
	
	if ! import_ui_system:
		push_error("LoadFiles ERROR") 
		return
	
	for path in files_path_ar:
		if IsValidLink(path) == true:
			var import_link := ImportLink.new()
			
			import_link.real_system_path = path
			import_link.name_obj = path.get_file()
			
			link_import_ar.append(import_link)
			
			import_ui_system.NewImportLink(import_link)

func IsValidLink( path : String ) -> bool:
	return true

	#var save_path := main_editor.GetActulaSavePath()
	#var save_name := UiEditorConst.Import + save_path.get_file()
	#var load_path = save_path.get_base_dir() + UiEditorConst.UiSplitChar + save_name
	
	#var load_data := ResourceLoader.load(load_path,"",ResourceLoader.CACHE_MODE_IGNORE_DEEP)
	#if load_data is LeFileSystem:
		#import_data = load_data
		#UpdateImportTree()
	#else:
		#import_data = LeFileSystem.new()
