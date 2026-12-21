extends Node
class_name MainRouter

signal LoadEditorSave
signal SaveEditorSave 

signal AppendImportLink ## ImportDataSystem
signal EraseImportLink ## ImportDataSystem
signal ClearImportLink ## ImportDataSystem

signal LoadScene(LeFile) ## SceneManager

signal AppendLocalGlobalVariable(String) ## VariableSpaceSystem
signal EraseLocalGlobalVariable(String) ## VariableSpaceSystem

@export var console : Console

func StartBake() -> void:
	if ! console:
		push_error("StartBake ERROR") 
		return
	
	LoadEditorSave.connect(console.NewMessage.bind(ConsoleConst.LoadEditorData))
	SaveEditorSave.connect(console.NewMessage.bind(ConsoleConst.SaveEditorData))
