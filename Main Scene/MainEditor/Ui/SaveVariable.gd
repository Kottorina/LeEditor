extends Node

@export var main_edit : MainEditor
@export var main_router : MainRouter
## ОБЯЗАТЕЛЬНО НУЖНО ДЛЯ КОРРЕКТНОЙ РАБОТЫ СОХРАНЕНИЯ 
@export var save_unic_name : String
@export var variable_name : String



const SaveTime := 1

func StartBake() -> void:
	if ! save_unic_name or ! variable_name or ! main_router:
		push_error("StartBake ERROR")
		return
	
	if ! main_router.SaveEditorSave.is_connected(SaveVariable):
		main_router.SaveEditorSave.connect(SaveVariable)
	
	var load_variable := main_edit.GetSettingValue(
		save_unic_name+variable_name
		)
	if ! variable_name in self:
		push_error("variable_name Is Not Has Self")
		return
	
	set(variable_name, load_variable)
	
func SaveVariable() -> void:
	if ! main_edit or ! save_unic_name or ! variable_name:
		push_error("NewSplitSize ERROR")
		return
	
	if ! variable_name in self:
		push_error("variable_name Is Not Has Self")
		return
	
	var save_variable = get(variable_name)
	main_edit.SetSettingValue(
		save_unic_name+variable_name,
		save_variable
		)
