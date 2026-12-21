extends EditorSystem
class_name VariableSpaceUi

@export_group("System")
@export var variable_space_system : VariableSpaceSystem

@export_group("Ui")
@export var VariableTabContainer : TabContainer
@export var VariableEnterButton : Button
@export var VariableTextLineEdit : LineEdit

var id_to_parent_cont : Dictionary
var space_id_to_var_text_to_node_dict : Dictionary

func StartBake() -> void:
	if ! VariableTabContainer or ! VariableEnterButton or ! VariableTextLineEdit or ! variable_space_system:
		push_error("StartBake ERROR") 
		return
	
	ResetFreeId()
	for child in VariableTabContainer.get_children():
		child.queue_free()
	
	id_to_parent_cont.clear()
	space_id_to_var_text_to_node_dict.clear()
	
	VariableEnterButton.text = VariableSpaceConst.UiEnterButtonText
	if ! VariableEnterButton.pressed.is_connected(NewVariablePressed): 
		VariableEnterButton.pressed.connect(NewVariablePressed)
	if ! VariableTextLineEdit.text_submitted.is_connected(NewVariablePressed): 
		VariableTextLineEdit.text_submitted.connect(NewVariablePressed)

func NewVariablePressed( var_text : String = VariableSpaceConst.NullText ) -> void:
	if ! VariableTextLineEdit:
		push_error("NewVariablePressed ERROR")
		return
	
	var_text = VariableTextLineEdit.text
	if var_text == VariableSpaceConst.NullText:
		push_warning("text Is Null")
		return
	
	var tab_ind := VariableTabContainer.current_tab
	## Id и Ind Равнозначны
	if ! id_to_parent_cont.has(tab_ind):
		push_error("id_to_parent_cont Not Has tab_ind")
		return
	
	var space_id = tab_ind
	
	var err := variable_space_system.AddNewVariable(space_id, var_text)
	if err != str(Error.OK):
		push_error(err) ## НУЖНО ВСПЛЫВАЮЩЕЕ ОКНО
		return
	VariableTextLineEdit.text = VariableSpaceConst.NullText

func GetCurrnetContainerId( container_id : int ) -> Container:
	if ! VariableTabContainer:
		push_error("GetCurrnetContainer ERROR") 
		return 
	
	if container_id == VariableSpaceConst.NullContainerId:
		var tab_ind := VariableTabContainer.current_tab
		## Id и Ind Равнозначны
		if ! id_to_parent_cont.has(tab_ind):
			push_error("id_to_parent_cont Not Has tab_ind")
			return
		
		return id_to_parent_cont[tab_ind]
	return

func AddNewSpace( space_name : String ) -> int:
	if ! VariableTabContainer:
		push_error("AddNewSpace ERROR") 
		return VariableSpaceConst.NullContainerId
	
	if not space_name is String:
		push_error("space_name Is Not String")
		return VariableSpaceConst.NullContainerId
	
	var space_id := GetFreeId()
	
	var local_tab_bar := TabBar.new()
	local_tab_bar.name = space_name
	VariableTabContainer.add_child(local_tab_bar)
	
	var margin_cont := MarginContainer.new()
	margin_cont.set_anchors_preset(Control.PRESET_FULL_RECT)
	local_tab_bar.add_child(margin_cont)
	
	var scroll_cont := ScrollContainer.new()
	scroll_cont.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin_cont.add_child(scroll_cont)
	
	var local_cont := VBoxContainer.new()
	local_cont.set_h_size_flags(Control.SIZE_EXPAND_FILL) 
	scroll_cont.add_child(local_cont)
	
	id_to_parent_cont[space_id] = local_cont
	
	return space_id


func AddNewVariable( space_id : int, var_text : String ) -> int:
	
	if ! id_to_parent_cont.has(space_id):
		push_error("id_to_parent_cont Not Has space_id")
		return Error.ERR_CANT_CREATE
	
	var container : Container = id_to_parent_cont[space_id]
	if ! container:
		push_error("container Is Null")
		return Error.ERR_CANT_CREATE
	
	var var_text_label := Label.new()
	var_text_label.text = var_text
	var_text_label.set_h_size_flags(Control.SIZE_EXPAND_FILL)
	
	var up_button := Button.new()
	up_button.text = VariableSpaceConst.UiUpButton
	up_button.pressed.connect(
		variable_space_system.UpVariable.bind(
			space_id,
			var_text
			)
		)
	var down_button := Button.new()
	down_button.text = VariableSpaceConst.UiDownButton
	down_button.pressed.connect(
		variable_space_system.DownVariable.bind(
			space_id,
			var_text
			)
		)
	#var v_box_cont := VBoxContainer.new()
	#v_box_cont.add_child(up_button)
	#v_box_cont.add_child(down_button)
	var del_button := Button.new()
	del_button.text = VariableSpaceConst.UiDelButton
	del_button.pressed.connect(
		variable_space_system.DelVariable.bind(
			space_id,
			var_text
			)
		)
	
	
	var main_cont := HBoxContainer.new()
	main_cont.add_child(var_text_label)
	#h_box_cont.add_child(v_box_cont)
	main_cont.add_child(up_button)
	main_cont.add_child(down_button)
	main_cont.add_child(del_button)
	
	container.add_child(main_cont)
	
	if space_id_to_var_text_to_node_dict.has(space_id):
		space_id_to_var_text_to_node_dict[space_id][var_text] = main_cont
	else:
		space_id_to_var_text_to_node_dict[space_id] = {var_text : main_cont}
	
	return Error.OK

const UpPLus := -1
func UpVariable( space_id : int, var_text : String ) -> Error:
	## НЕОБХОДИМА ПРОВЕРКА
	var node : Node = space_id_to_var_text_to_node_dict[space_id][var_text]
	var parent = node.get_parent()
	
	parent.move_child(node, node.get_index()+UpPLus)
	
	return Error.OK

const DownPLus := 1
func DownVariable( space_id : int, var_text : String ) -> Error:
	## НЕОБХОДИМА ПРОВЕРКА
	var node : Node = space_id_to_var_text_to_node_dict[space_id][var_text]
	var parent = node.get_parent()
	
	parent.move_child(node, node.get_index()+DownPLus)
	
	return Error.OK

func DelVariableItem( space_id : int, var_text : String ):
	## НЕОБХОДИМА ПРОВЕРКА
	var node : Node = space_id_to_var_text_to_node_dict[space_id][var_text]
	node.queue_free()
	
	space_id_to_var_text_to_node_dict[space_id].erase(var_text)
	
	#var global_tab_bar := TabBar.new()
	#global_tab_bar.name = VariableSpaceConst.UiGlobalVariableName
	#var global_cont := VBoxContainer.new()
	#
	#VariableTabContainer.add_child(global_tab_bar)
	#global_tab_bar.add_child(global_cont)
	#container_id_to_parent_cont[GetFreeId()] = global_cont
	



#func GetCurrnetContainerId( container_id : int ) -> Container:
	#if ! VariableTabContainer:
		#push_error("GetCurrnetContainer ERROR") 
		#return 
	#
	#if container_id == VariableSpaceConst.NullContainerId:
		#var tab_ind := VariableTabContainer.current_tab
		### Id и Ind Равнозначны
		#if ! id_to_parent_cont.has(tab_ind):
			#push_error("id_to_parent_cont Not Has tab_ind")
			#return
		#
		#return id_to_parent_cont[tab_ind]
	#
	#
	#
	#return
