extends Node
class_name ImportUiSystem
## Загружаеть строго перед ImportDataSystem

@export_group("Ui")
@export var import_button : Button
@export var import_tree : Tree

@export_group("System")
@export var import_data_system : ImportDataSystem

func StartBake() -> void:
	if ! import_data_system or ! import_button:
		push_error("StartBake ERROR")
		return

	import_button.text = UiEditorConst.Import
	if ! import_button.pressed.is_connected(import_data_system.Import):
		import_button.pressed.connect(import_data_system.Import)
	
	import_tree.clear()
	import_tree.create_item() ## root item

func UpdateImportTree() -> void:
	if ! import_tree:
		push_error("UpdateImportTree ERROR") 
		return

func NewImportLink( new_import_link : ImportLink ) -> void:
	
	if ! import_tree:
		push_error("NewImportLink ERROR") 
		return
	
	print("!")
	# путь
	
	var new_item = import_tree.create_item()
	print(new_import_link.name_obj)
	new_item.set_text(BaseColums,new_import_link.name_obj)

const BaseColums : int = 0 
