extends EditorSystem
class_name ImportUiSystem
## Загружаеть строго перед ImportDataSystem

@export_group("Ui")
@export var import_container : Container
@export var import_button : Button
@export var import_tree : Tree

@export_group("System")
@export var import_data_system : ImportDataSystem

var main_popup_menu : PopupMenu
var popup_is_to_calable : Dictionary

func StartBake() -> void:
	if ! import_data_system or ! import_button or ! import_tree:
		push_error("StartBake ERROR")
		return

	import_button.text = UiEditorConst.Import
	if ! import_button.pressed.is_connected(import_data_system.Import):
		import_button.pressed.connect(import_data_system.Import)
	
	import_tree.clear()
	import_tree.create_item() ## root item
	
	if ! main_popup_menu:
		main_popup_menu = PopupMenu.new()
		import_tree.add_child(main_popup_menu)
		
		var id = GetFreeId()
		main_popup_menu.add_item(UiEditorConst.Del,id)
		popup_is_to_calable[id] = Callable(self,"DelSelectedId")
	
	
	if ! main_popup_menu.id_pressed.is_connected(MainPopupMenuPressed):
		main_popup_menu.id_pressed.connect(MainPopupMenuPressed)
	
	if ! import_tree.gui_input.is_connected(TreePreesed):
		import_tree.gui_input.connect(TreePreesed)

func MainPopupMenuPressed( id : int) -> void:
	if popup_is_to_calable.has(id):
		var cal = popup_is_to_calable[id]
		if cal is Callable:
			if cal.is_valid():
				cal.call()

var tree_item_to_import_link : Dictionary
func NewImportLink( new_import_link : ImportLink ) -> void:
	
	if ! import_tree:
		push_error("NewImportLink ERROR") 
		return
	
	var new_item = import_tree.create_item()
	new_item.set_text(BaseColums,new_import_link.name_obj)
	
	tree_item_to_import_link[new_item] = new_import_link

func ClearImportLink() -> void:
	if ! import_tree:
		push_error("ClearImportLink ERROR")
		return
	tree_item_to_import_link.clear()
	ResetFreeId()
	import_tree.clear()
	import_tree.create_item() ## root item
	

const BaseColums : int = 0 

func TreePreesed( event : InputEvent ) -> void:
	
	if ! import_container:
		push_error("TreePreesed: ERROR")
		return
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			main_popup_menu.position = Vector2i(import_container.get_global_mouse_position())
			main_popup_menu.popup()

func DelSelectedId() -> void:
	var sel_tree_item : TreeItem = import_tree.get_selected()
	if sel_tree_item:
		var import_link = tree_item_to_import_link[sel_tree_item]
		if import_link is ImportLink:
			import_data_system.DelImportLink(import_link)
			sel_tree_item.free()
