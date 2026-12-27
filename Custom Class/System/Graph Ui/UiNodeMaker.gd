extends EditorSystem
class_name UiNodeMaker

@export_group("System")
@export var graph_manager : GraphManager
@export var main_editor : MainEditor
@export var ui_node_option_button_manager : UiNodeOptionButtonManager


var id_to_editor_graph_node_dict : Dictionary

var empty_instruction_key : String

func StartBake() -> void:
	if ! main_editor:
		push_error("main_editor Is Null")
		return
	
	var empty_instr : GraphNodeMainInstr = main_editor.empty_graph_node_instr
	if ! empty_instr:
		push_error("empty_instr Is Null")
		return
	empty_instruction_key = empty_instr.resource_path.get_file().get_basename()

const NAME_LABEL_IND := 0
func MakeNewGraphNode(
	ui_node_main_instr : GraphNodeMainInstr, coord : Vector2 = Vector2.ZERO,
	graph_node_data : GraphNodeData = null
	) -> int:
	
	if ! graph_manager or ! ui_node_option_button_manager:
		push_error("MakeNewGraphNode ERROR")
		return NullId
	
	var new_graph_node := EditorGraphNode.new()
	
	## Меняем Положение Заголовка
	var titlebar = new_graph_node.get_titlebar_hbox()
	var title_label := titlebar.get_child(NAME_LABEL_IND) as Label
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	var title := ui_node_main_instr.GetTitle()

	new_graph_node.title = title
	
	new_graph_node.position_offset = coord
	
	new_graph_node.type = ui_node_main_instr.type
	
	new_graph_node.instruction_key = ui_node_main_instr.instruction_key
	
	var port_ind = 0
	for layer : GraphNodeLayerInstr in ui_node_main_instr.layer_instr_ar:
		
		var child_node : Control ## КОНТЕЙНЕР
		var active_node : Control ## НОД ДЛЯ ВВОДА ДАННЫХ
		
		var title_layer_node : String
		if layer.is_custom_title:
			title_layer_node = layer.custom_title
		else:
			title_layer_node = UiEditorConst.UiGraphNodeLayer[layer.title]
		
		match layer.body_node:
			EditorConst.BodyNode.Label_:
				active_node = Label.new()
				active_node.horizontal_alignment = GraphNodeConstants.LABEL_HORIZONTAL_ALIGNMENT
				active_node.text = title_layer_node
				new_graph_node.add_child(active_node)
			
			EditorConst.BodyNode.SpinBox_:
				child_node = HBoxContainer.new()
				
				new_graph_node.add_child(child_node)
				var label = Label.new()
				label.text = title_layer_node
				label.set_h_size_flags(Control.SIZE_EXPAND_FILL)
				
				active_node = SpinBox.new()
				active_node.step = GraphNodeConstants.SPINBOX_INT_STEP
				
				child_node.add_child(label)
				child_node.add_child(active_node)
				
				if graph_node_data != null:
					var data = graph_node_data.GetData(layer.body_data_key)
					if data != null:
						active_node.value = data
					else:
						push_warning("Data Is Null")
			EditorConst.BodyNode.SpinBoxFloat_:
				child_node = HBoxContainer.new()
				
				new_graph_node.add_child(child_node)
				var label = Label.new()
				label.text = title_layer_node
				label.set_h_size_flags(Control.SIZE_EXPAND_FILL)
				
				active_node = SpinBox.new()
				active_node.step = GraphNodeConstants.SPINBOX_FLOAT_STEP
				
				child_node.add_child(label)
				child_node.add_child(active_node)
				
				if graph_node_data != null:
					var data = graph_node_data.GetData(layer.body_data_key)
					if data != null:
						active_node.value = data
					else:
						push_warning("Data Is Null")
			EditorConst.BodyNode.TextEdit_:
				child_node = HBoxContainer.new()
				
				var label = Label.new()
				label.text = title_layer_node
				label.set_h_size_flags(Control.SIZE_EXPAND_FILL)
				
				active_node = TextEdit.new()
				active_node.scroll_fit_content_height = GraphNodeConstants.TEXT_FIT_CONTENT_HEIGHT
				active_node.scroll_fit_content_width = GraphNodeConstants.TEXT_FIT_CONTENT_WIDTH
				active_node.custom_minimum_size.x = GraphNodeConstants.TEXT_MINIMUM_SIZE_X
				
				new_graph_node.add_child(child_node)
				child_node.add_child(label)
				child_node.add_child(active_node)
				if graph_node_data != null:
					var data = graph_node_data.GetData(layer.body_data_key)
					if data != null:
						if data is String:
							active_node.text = data
						else:
							push_warning("Data Type Error") 
					else:
						push_warning("Data Is Null")
			EditorConst.BodyNode.CheckBox_:
				child_node = HBoxContainer.new()
				
				var label = Label.new()
				label.text = title_layer_node
				label.set_h_size_flags(Control.SIZE_EXPAND_FILL)
				
				active_node = CheckBox.new()
				
				new_graph_node.add_child(child_node)
				child_node.add_child(label)
				child_node.add_child(active_node)
				if graph_node_data != null:
					var data = graph_node_data.GetData(layer.body_data_key)
					if data != null:
						if data is bool:
							active_node.button_pressed = data
						else:
							push_warning("Data Type Error")
					else:
						push_warning("Data Is Null")
			EditorConst.BodyNode.OptionButton_:
				child_node = HBoxContainer.new()
				
				var label = Label.new()
				label.text = title_layer_node
				label.set_h_size_flags(Control.SIZE_EXPAND_FILL)
				
				active_node = ui_node_option_button_manager.GetOptionButtonFromCategory(
					layer.option_button_category
					)
				new_graph_node.add_child(child_node)
				child_node.add_child(label)
				child_node.add_child(active_node)
				
				var data : Variant
				if graph_node_data:
					data = graph_node_data.GetData(layer.body_data_key)
				var ind = ui_node_option_button_manager.GetIndexFromData(
					data,
					active_node,
					)
				active_node.select(ind)
				
				if active_node is OptionButton:
					new_graph_node.option_button_ar.append(active_node)
				else:
					push_error("active_node Is Not OptionButton")
			
		new_graph_node.set_slot(
			port_ind,
			layer.is_left,
			EditorConst.ConnectorValue[layer.left_connector_type],
			EditorConst.ConnectorColor[layer.left_connector_type],
			layer.is_right,
			EditorConst.ConnectorValue[layer.right_connector_type],
			EditorConst.ConnectorColor[layer.right_connector_type],
			)
		
		if layer.body_data_key != EditorConst.DataKey.Nothing:
			var new_metadata := GraphNodeMetadata.new()
			new_metadata.port_num
			new_metadata.data_key = layer.body_data_key
			new_metadata.ui_node = active_node
			new_metadata.ui_node_type = layer.body_node
			
			new_graph_node.metadata_ar.append(new_metadata)
		
		port_ind += 1
	
	graph_manager.add_child(new_graph_node)
	
	var id = GetFreeId()
	id_to_editor_graph_node_dict[id] = new_graph_node
	return id

func FromIdToEditorGraphNode(id : int) -> EditorGraphNode:
	if id_to_editor_graph_node_dict.has(id):
		return id_to_editor_graph_node_dict[id]
	return

func MakeConnection(from_id, from_port, to_id, to_port) -> void:
	if IdIsValid(from_id) and IdIsValid(to_id):
		graph_manager.connect_node(
			id_to_editor_graph_node_dict[from_id].name,
			from_port,
			id_to_editor_graph_node_dict[to_id].name,
			to_port,
		)

func IdIsValid( id : int) -> bool:
	if id_to_editor_graph_node_dict.has(id):
		#print(id_to_editor_graph_node_dict[id].instruction_key, " : ", empty_instruction_key)
		if id_to_editor_graph_node_dict[id].instruction_key != empty_instruction_key:
			return true
	return false
