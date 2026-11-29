extends Node
class_name MainEditor

var editor_data : LeFileSystem
@export var editor_setting : EditorSetting ## ДЛЯ СОХРАНЕНИЯ СОСТОЯНИЯ РЕДАКТОРА

@export var editor_layer_dir_path : String = "res://addons/LeEditor/Objects/Layers/Editor"
@export var graph_node_main_instr_path : String = "res://addons/LeEditor/Objects/Ui Node Instr/"
@export var link_layer_dir_path : String = "res://addons/LeEditor/Objects/Layers/Link"

@export_group("System")
@export var export_data_system : ExportDataSystem
@export var import_data_system : ImportDataSystem
@export var system_ar : Array[Node] # Определяет Порядок Загрузки, В Случае Изменения - Дебажить!

@export_group("ui")
@export var FileNameLab : Label
@export var empty_graph_node_instr : GraphNodeMainInstr
@export var direction_graph_node_instr : GraphNodeMainInstr

signal UpdateEditorSave
signal LoadEditorSave

const f_set_setting_value : String = "SetSettingValue"
const f_get_setting_value : String = "GetSettingValue"

const F_SaveCurentData : String = "SaveCurrentEditorData"
const F_NewPath : String =  "NewPath"

func _ready() -> void:
	
	## ВРЕМЯ НА ПОДГОТОВКУ ДЛЯ GraphEdit, без нее выдает некоретные результаты
	await get_tree().process_frame
	
	if ! editor_setting or ! FileNameLab:
		push_error("LOAD editor_setting ERROR")
		return
	
	BakeSystem()
	
	FileNameLab.text = UiEditorConst.Empty
	LoadEditorData(editor_setting.path_to_editor_data) 
	

func BakeSystem() -> void:
	for system : Node in system_ar:
		if system: 
			var cal := Callable(system,EditorSystem.StartBake_F)
			if cal.is_valid():
				cal.call() ## is_valid() Has A Bug
			else:
				print(system.name," Dont Have Func ",EditorSystem.StartBake_F)

func OnLoadSaveLoadSystem() -> void:
	for system : Node in system_ar:
		var cal := Callable(system,EditorSystem.StartLoadSave_F)
		if cal.is_valid():
			cal.call() ## is_valid() Has A Bug
		#else:
			
	
func GetActulaSavePath() -> String:
	if ! editor_setting.path_to_editor_data:
		push_error("editor_setting.path_to_editor_data Is Null")
	return editor_setting.path_to_editor_data

func GetArrayFromScriptAndDir( path : String, find_script : Script ) -> Array:
	var return_ar : Array = []
	var file_ar : Array[Resource] = GetFilesFromPathRecurs(path)
	for file in file_ar:
		if file.get_script() == find_script:
			return_ar.append(file)
	return return_ar

func GetFilesFromPathRecurs( path : String) ->  Array[Resource]:
	var dir = DirAccess.open(path)
	if !dir:
		return []
	
	var file_ar : Array[Resource] = []
	
	for file_name in dir.get_files():
		var file = load(path.path_join(file_name))
		file.resource_name = file_name.trim_suffix(".tres")
		file_ar.append(file)
	
	for dir_path in dir.get_directories():
		var new_path = path.path_join(dir_path)
		var deep_file_ar : Array[Resource] = GetFilesFromPathRecurs(new_path)
		file_ar.append_array(deep_file_ar)
	
	return file_ar

func GetArEditorlayers() -> Array:
	var ar = GetArrayFromScriptAndDir( editor_layer_dir_path, EditorLayer )
	return ar
func GetArGraphNodeInstrUiInstr() -> Array:
	var ar = GetArrayFromScriptAndDir( graph_node_main_instr_path, GraphNodeMainInstr )
	return ar

func LoadEditorData( path : String ) -> void:
	var load_node : Variant
	if FileAccess.file_exists(path):
		load_node = ResourceLoader.load( path,"",ResourceLoader.CACHE_MODE_IGNORE )
		if load_node is LeFileSystem:
			FileNameLab.text = path.get_file()
			editor_data = load_node
			editor_setting.path_to_editor_data = path
			
			LoadEditorSave.emit()
			
			SaveEditorSetting() 
			OnLoadSaveLoadSystem()
			
			return
	push_warning("Load LeFileSystem ERROR")


func NewPath() -> void:
	var file_dial = FileDialog.new()
	file_dial.use_native_dialog = true
	file_dial.access = FileDialog.ACCESS_FILESYSTEM
	file_dial.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dial.file_selected.connect(LoadEditorData)
	file_dial.show()

func GetSettingValue(data_key : String) -> Variant:
	if ! editor_setting:
		push_error("editor_setting Is Null")
		return
	return editor_setting.get(data_key)
func SetSettingValue(data_key : String, value : Variant) -> void:
	if ! editor_setting:
		push_error("editor_setting Is Null")
		return
	editor_setting.set(data_key,value)
	SaveEditorSetting()

func GetActualEditorSave() -> LeFileSystem:
	if editor_data:
		return editor_data
	return 

##СОХРАНЯЕТ ФАЙЛ ДАННЫХ LeFileSystem
func SaveCurrentEditorData() -> void:
	
	if GetSettingValue(EditorSetting.name_is_auto_export):
		export_data_system.Export()
	import_data_system.Save()
	
	var editor_data = GetActualEditorSave()
	if ! editor_data or ! editor_setting.path_to_editor_data or ! export_data_system:
		push_error("editor_data Save ERROR")
		return
	
	for system : Node in system_ar:
		var cal := Callable(system,EditorSystem.GetSaveContainer_F)
		if cal.is_valid():
			var save_cont : SaveContainer = cal.call()
			if ! save_cont:
				push_error("Save Container Is Null")
				continue
			if ! save_cont.data_key or ! save_cont.le_file_ar:
				push_error("Save Container ERROR")
				continue
			editor_data.RewritingCategory(save_cont.data_key,save_cont.le_file_ar)
		#else:
			#print(system.name," Dont Have ", EditorConst.GetSaveContainer) 
	var er = ResourceSaver.save(editor_data, editor_setting.path_to_editor_data)
	if er == Error.OK:
		print("_Save CurrentEditorData")
	else:
		push_error("_Save ERROR")
	
	UpdateEditorSave.emit()

## СОХРАНЯЕТ ФАЙЛ НАСТРОЕК
func SaveEditorSetting() -> void:
	if ! editor_setting:
		push_error("editor_setting Is Null")
		return 
	ResourceSaver.save(editor_setting)
	print("_Save EditorSetting")

#Array[EditorObjectLayer] ## Для обработки разных данных 
#: Array[PathNode] ## Для обработки зависимостей
#@export_group("Managers")
#@export var file_save_load : Node
#@export var path_manager : Node
#
### БАЗОВЫЕ НАСТРОЙКИ
#func _ready() -> void:
	#file_save_load.edditor_save_data = editor_save_data
	#path_manager.UpdateBaseUi(path_obj_layer)
