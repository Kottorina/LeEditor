extends Node
class_name VariableSpaceSystem

@export_group("System")
@export var variable_space_ui : VariableSpaceUi
@export var main_editor : MainEditor

var space_to_variable_array_dict : Dictionary ## Сами Переменные

var id_to_space_dict : Dictionary ## Разметка Ui
var space_to_id_dict : Dictionary

func StartBake() -> void:
	
	if ! variable_space_ui or ! main_editor:
		push_error("StartBake ERROR")
		return
	
	id_to_space_dict.clear()
	space_to_id_dict.clear()
	
	space_to_variable_array_dict.clear()
	
	for space in VariableSpaceConst.SpaceDict.keys():
		
		var space_name = VariableSpaceConst.SpaceDict[space]
		var space_id := variable_space_ui.AddNewSpace(space_name)
		if space_id == VariableSpaceConst.NullContainerId:
			push_error("AddNewSpace ERROR")
			return
		
		id_to_space_dict[space_id] = space
		space_to_id_dict[space] = space_id
		
		space_to_variable_array_dict[space] = [] as Array[String]
	
	if ! main_editor.main_router.SaveEditorSave.is_connected(StartSaveCurrentData):
		main_editor.main_router.SaveEditorSave.connect(StartSaveCurrentData)
	
	if ! main_editor.main_router.LoadScene.is_connected(LoadLocalVariableSpace):
		main_editor.main_router.LoadScene.connect(LoadLocalVariableSpace)


func StartSaveCurrentData() -> void:
	if  ! main_editor:
		push_error("StartBake ERROR") 
		return
	
	var editor_save : LeFileSystem = main_editor.GetActualEditorSave()
	if ! editor_save:
		push_error("editor_save Is Null")
		return
	
	var variable_space_file = LoadVariableSpaceFile(editor_save)
	if ! variable_space_file:
		push_error("variable_space_file Is Null")
		variable_space_file = LeFile.new()
	
	var save_data : Dictionary
	save_data[
		VariableSpaceConst.SpaceEnum.VariableGlobal
		] = space_to_variable_array_dict[
			VariableSpaceConst.SpaceEnum.VariableGlobal
			]
	save_data[
		VariableSpaceConst.SpaceEnum.SignalGlobal
		] = space_to_variable_array_dict[
			VariableSpaceConst.SpaceEnum.SignalGlobal
			]
	
	variable_space_file.data = save_data
	
	editor_save.AddObjInArray(
		EditorLeFileConst.TechCategoryInEditorSaveData,
		variable_space_file,
		EditorLeFileConst.VariableSpacedictLeFileId,
		true
		)
	

func StartLoadSave( editor_save : LeFileSystem ) -> void:
	if ! editor_save:
		push_error("editor_save Is Null")
		return
	
	var variable_space_file = LoadVariableSpaceFile(editor_save)
	if ! variable_space_file:
		push_error("variable_space_file Is Null")
		return
	
	if not variable_space_file.data is Dictionary:
		push_error("variable_space_file.data Is Not Dictionary")
		return
	
	var save_file = variable_space_file.data
	for category in save_file.keys():
		
		if ! space_to_id_dict.has(category):
			push_warning("space_to_id_dict Not Has global_space")
			continue
		
		var space_id = space_to_id_dict[category]
		if ! save_file[category] is Array[String]:
			push_error("save_file[category] Is Not Array[String]")
			continue
		for variable : String in save_file[category]:
			AddNewVariable(space_id,variable)
	

	#
	#var global_space_id = space_to_id_dict[
		#VariableSpaceConst.SpaceEnum.Global
		#]
	#var global_variable_ar : Array = variable_space_file.data
	#for var_text in global_variable_ar:
		#AddNewVariable(global_space_id,var_text)

func LoadVariableSpaceFile( editor_save : LeFileSystem ) -> LeFile:
	var variable_space_file = editor_save.GetObjectFromId(
		EditorLeFileConst.TechCategoryInEditorSaveData,
		EditorLeFileConst.VariableSpacedictLeFileId
		)
	if variable_space_file is Error:
		push_warning("ERROR CODE: ",variable_space_file)
		return
	return variable_space_file

func LoadLocalVariableSpace( le_file : LeSceneFile ) -> void:
	
	if ! space_to_id_dict.has(VariableSpaceConst.SpaceEnum.VariableLocal):
		push_warning("space_to_id_dict Not Has global_space")
		return
	
	await ClearSpace(VariableSpaceConst.SpaceEnum.VariableLocal)
	
	var local_variable_space_id = space_to_id_dict[
		VariableSpaceConst.SpaceEnum.VariableLocal
		]
	var local_variable_variable_ar : Array = le_file.variable_space
	for var_text in local_variable_variable_ar:
		AddNewVariable(local_variable_space_id,var_text)

	if ! space_to_id_dict.has(VariableSpaceConst.SpaceEnum.SignalLocal):
		push_warning("space_to_id_dict Not Has global_space")
		return
	
	await ClearSpace(VariableSpaceConst.SpaceEnum.SignalLocal)
	
	var local_signal_space_id = space_to_id_dict[
		VariableSpaceConst.SpaceEnum.SignalLocal
		]
	var local_signal_variable_ar : Array = le_file.signal_space
	for var_text in local_signal_variable_ar:
		AddNewVariable(local_signal_space_id,var_text)

func ClearSpace( space_enum : VariableSpaceConst.SpaceEnum ) -> void:
	if ! space_to_variable_array_dict.has(space_enum) or ! space_to_id_dict.has(space_enum):
		push_warning("space_to_id_dict Not Has space_enum")
		return
	
	var space_ia = space_to_id_dict[space_enum]
	var variable_ar : Array[String] = space_to_variable_array_dict[
		space_enum
		].duplicate()
	for var_text in variable_ar:
		var err = DelVariable(space_ia,var_text)

func AddNewVariable( space_id : int, var_text : String ) -> String:

	var variable_ar : Array = GetVariableAr(space_id, var_text)
	if variable_ar.size() > ErrorcInd:
		if variable_ar[ErrorcInd] is Error:
			return str(variable_ar[ErrorcInd])
	if variable_ar.has(var_text):
		return VariableSpaceConst.UiVariableExists
	
	var err := variable_space_ui.AddNewVariable(space_id, var_text)
	if err != Error.OK:
		push_error("AddNewVariable ERROR")
		return str(err)
	
	variable_ar.append(var_text)
	
	var space : int = id_to_space_dict[space_id]
	var space_name : String = VariableSpaceConst.SpaceDict[space]
	var variable_cont := VariableCont.new()
	
	variable_cont.space_enum = space
	variable_cont.variable_text = (space_name + UiEditorConst.UiSplitChar + var_text)
	
	main_editor.main_router.AppendVariableCont.emit(variable_cont)
	
	return str(Error.OK)


const NullFind := -1
const MinMoveInd := 0
const UpPlus := -1
func UpVariable( space_id : int, var_text : String ) -> void:
	var variable_ar : Array = GetVariableAr(space_id, var_text)
	if variable_ar.size() > ErrorcInd:
		if variable_ar[ErrorcInd] is Error:
			return str(variable_ar[ErrorcInd])
	
	var move_ind := variable_ar.find(var_text)
	if move_ind == NullFind:
		return
	
	if move_ind <= MinMoveInd or move_ind >= variable_ar.size():
		return
	
	var err = variable_space_ui.UpVariable(space_id,var_text)
	if err != Error.OK:
		push_error("UpVariable ERROR: ",err)
		return
	
	var buf = variable_ar[move_ind+UpPlus]
	variable_ar[move_ind+UpPlus] = variable_ar[move_ind]
	variable_ar[move_ind] = buf

const DownPlus := 1
func DownVariable( space_id : int, var_text : String ) -> void:
	var variable_ar : Array = GetVariableAr(space_id, var_text)
	if variable_ar.size() > ErrorcInd:
		if variable_ar[ErrorcInd] is Error:
			return str(variable_ar[ErrorcInd])
	
	var move_ind := variable_ar.find(var_text)
	if move_ind == NullFind:
		return
	
	if (move_ind + DownPlus) >= variable_ar.size():
		return
	
	var err = variable_space_ui.DownVariable(space_id,var_text)
	if err != Error.OK:
		push_error("UpVariable ERROR: ",err)
		return
	
	var buf = variable_ar[move_ind+DownPlus]
	variable_ar[move_ind+DownPlus] = variable_ar[move_ind]
	variable_ar[move_ind] = buf

func DelVariable( space_id : int, var_text : String ) -> Error:
	var variable_ar : Array = GetVariableAr(space_id, var_text)
	if variable_ar.size() > ErrorcInd:
		if variable_ar[ErrorcInd] is Error:
			return variable_ar[ErrorcInd]
	variable_space_ui.DelVariableItem( space_id, var_text )
	variable_ar.erase(var_text)
	
	var space : int = id_to_space_dict[space_id]
	var space_name : String = VariableSpaceConst.SpaceDict[space]
	var variable_cont := VariableCont.new()
	
	variable_cont.space_enum = space
	variable_cont.variable_text = (space_name + UiEditorConst.UiSplitChar + var_text)
	
	main_editor.main_router.EraseVariableCont.emit(variable_cont)
	
	return Error.OK
	

const ErrorcInd := 0
func GetVariableAr( space_id : int, var_text : String ) -> Array:
	if ! id_to_space_dict.has(space_id):
		push_error("id_to_space_dict Not Has space_id")
		return [Error.FAILED]
	var space_name = id_to_space_dict[space_id]
	
	if ! space_to_variable_array_dict.has(space_name):
		push_error("id_to_space_dict Not Has space_id")
		return [Error.FAILED]
	
	var variable_ar : Array = space_to_variable_array_dict[space_name]
	return variable_ar

func GetVariableFromEnum( space_enum : VariableSpaceConst.SpaceEnum ) -> Array[String]:
	var variable_ar : Array[String]
	
	if ! space_to_variable_array_dict.has(space_enum):
		push_warning("space_to_id_dict Not Has space_enum")
		return variable_ar
	
	variable_ar = space_to_variable_array_dict[space_enum]
	
	#for var_text in space_to_variable_array_dict[space_enum]:
		#if not var_text is String:
			#push_error("var_text Is Not String")
			#return variable_ar
		#variable_ar.append(var_text)
	return variable_ar
