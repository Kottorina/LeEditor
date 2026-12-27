extends Node
class_name MainEditor

var editor_data : LeFileSystem

## ДЛЯ СОХРАНЕНИЯ СОСТОЯНИЯ РЕДАКТОРА
@export var setting_data : SettingData = preload("res://addons/LeEditor/Objects/EditorSetting.tres")


@export var editor_layer_dir_path : String = "res://addons/LeEditor/Objects/Layers"
@export var graph_node_main_instr_path : String = "res://addons/LeEditor/Objects/Ui Node Instr/"
@export var link_layer_dir_path : String = "res://addons/LeEditor/Objects/Layers/Link"
@export var baker_rule_main_library := "res://addons/LeEditor/Objects/Baker Rule/Library/"

@export var main_router : MainRouter

@export_group("System")
@export var export_data_system : ExportDataSystem
@export var import_data_system : ImportDataSystem
@export var file_finder_system : FileFinder
## Определяет Порядок Запекания, В Случае Изменения - Дебажить!
@export var system_ar : Array[Node] 
## Определяет Порядок Загрузки, В Случае Изменения - Дебажить!
@export var load_system_ar : Array[Node]

## Для Дополнительных Ui нодов, 
@export var system_ui_ar : Array[Control] 

@export_group("ui")
@export var FileNameLab : Label
@export var empty_graph_node_instr : GraphNodeMainInstr
@export var direction_graph_node_instr : GraphNodeMainInstr

const f_set_setting_value : String = "SetSettingValue"
const f_get_setting_value : String = "GetSettingValue"

const F_SaveCurentData : String = "SaveCurrentEditorData"
const F_NewPath : String =  "NewPath"

func _ready() -> void:
	
	## ВРЕМЯ НА ПОДГОТОВКУ ДЛЯ GraphEdit, без нее выдает некоретные результаты. Да, быг движка
	await get_tree().process_frame
	
	if ! export_data_system or ! import_data_system or ! file_finder_system:
		push_error("System Load ERROR")
		return
	
	if ! setting_data or ! FileNameLab:
		push_error("LOAD editor_setting ERROR")
		return
	
	BakeSystem(system_ar)
	BakeSystem(system_ui_ar)
	
	FileNameLab.text = UiEditorConst.Empty
	
	var path_to_editor_data := GetSettingValue(SettingData.PathToEditorData)
	if not path_to_editor_data is String:
		push_error("path_to_editor_data Is Not String")
		return
	LoadEditorData(path_to_editor_data) 


func BakeSystem( current_system_ar : Array ) -> void:
	for system  in current_system_ar:
		if system: 
			var cal := Callable(system,EditorSystem.StartBake_F)
			if cal.is_valid():
				cal.call() ## is_valid() Has A Bug
			else:
				print(system.name," Dont Have Func ",EditorSystem.StartBake_F)
func LoadSystem( current_system_ar : Array ) -> void:
	var actual_save : LeFileSystem = GetActualEditorSave()
	
	for system  in current_system_ar:
		if system: 
			var cal := Callable(system,EditorSystem.StartLoadSave_F).bind(actual_save)
			if cal.is_valid():
				cal.call() ## is_valid() Has A Bug
			else:
				print(system.name," Dont Have Func ",EditorSystem.StartBake_F)

func GetActulaSavePath() -> String:
	var path_to_editor_data := GetSettingValue(SettingData.PathToEditorData)
	if ! path_to_editor_data:
		push_error("editor_setting.path_to_editor_data Is Null")
		return NullPathToEditorData
	return path_to_editor_data

const NullPathToEditorData := ""

func GetArEditorlayers() -> Array:
	var ar = file_finder_system.GetArrayFromScriptAndDir( editor_layer_dir_path, EditorLayer )
	return ar
func GetArGraphNodeInstrUiInstr() -> Array:
	var ar = file_finder_system.GetArrayFromScriptAndDir( graph_node_main_instr_path, GraphNodeMainInstr )
	return ar
func GetArBakerRule() -> Array:
	var ar = file_finder_system.GetArrayFromScriptAndDir( 
		baker_rule_main_library, 
		BakerRule 
		)
	return ar


func LoadEditorData( path : String ) -> void:
	var load_node : Variant
	if FileAccess.file_exists(path):
		load_node = ResourceLoader.load( path,"",ResourceLoader.CACHE_MODE_IGNORE )
		if load_node is LeFileSystem:
			FileNameLab.text = path.get_file()
			editor_data = load_node
			SetSettingValue(SettingData.PathToEditorData,path) 
			
			LoadSystem(load_system_ar)
			main_router.LoadEditorSave.emit()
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
	if ! setting_data:
		push_error("curent_setting_data Is Null")
		return
	if ! setting_data.data.has(data_key):
		push_warning("data_key Is Null: ",data_key)
		return
	return setting_data.data[data_key]

func SetSettingValue(data_key : String, value : Variant):
	if ! setting_data:
		push_error("curent_setting_data Is Null")
		return
	setting_data.data[data_key] = value
	SaveCurentSettingData()


func GetActualEditorSave() -> LeFileSystem:
	if editor_data:
		return editor_data
	return 

##СОХРАНЯЕТ ФАЙЛ ДАННЫХ LeFileSystem
func SaveCurrentEditorData() -> void:
	
	var editor_data = GetActualEditorSave()
	if ! editor_data or ! setting_data or ! export_data_system:
		push_error("editor_data Save ERROR")
		return
	
	## Он Вначале, Так Как Сохраняет Дополнительные Данные
	main_router.SaveEditorSave.emit()
	
	## Костыль, изменить на сигнал
	import_data_system.Save()
	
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
	
	var path_to_editor_data := GetSettingValue(SettingData.PathToEditorData)
	var er = ResourceSaver.save(editor_data, path_to_editor_data)
	
	if er == Error.OK:
		print("_Save CurrentEditorData")
	else:
		push_error("_Save ERROR")
		
	# Он в конце, так и надо!!!
	if GetSettingValue(SettingData.name_is_auto_export):
		export_data_system.Export()

## СОХРАНЯЕТ ФАЙЛ НАСТРОЕК
func SaveCurentSettingData() -> void:
	if ! setting_data:
		push_error("editor_setting Is Null")
		return 
	ResourceSaver.save(setting_data)
	#print("_Save EditorSetting")
