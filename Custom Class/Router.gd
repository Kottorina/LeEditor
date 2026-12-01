extends Node
class_name MainRouter

signal LoadEditorSave
signal SaveEditorSave 

signal AppendImportLink ## ImportLink
signal EraseImportLink ## ImportLink
signal ClearImportLink 

@export var console : Console

func StartBake() -> void:
	if ! console:
		push_error("StartBake ERROR") 
		return
	
	LoadEditorSave.connect(console.NewMessage.bind(ConsoleConst.LoadEditorData))
	SaveEditorSave.connect(console.NewMessage.bind(ConsoleConst.SaveEditorData))
