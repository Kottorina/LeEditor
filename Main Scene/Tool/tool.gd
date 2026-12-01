@tool
extends Node

## Для сохранения и загрузки истинного значения enum

@export var file_finder_system : FileFinder

@export_tool_button("save_ui_editor") var save_ui_editor = SaveUiData

const Type := "type"
const UiCategory := "ui_category"

const NullDataKey := "Nothing"

func SaveUiData() -> void:
	var all_graph_node_main_instr_ar := file_finder_system.GetArrayFromScriptAndDir(
		graph_node_main_instr_path, GraphNodeMainInstr
		)
	
	for node in all_graph_node_main_instr_ar:
		if node is GraphNodeMainInstr:
			
			node.save_data.clear()
			
			node.save_data[Type] = EditorConst.GraphNodeType.keys()[node.type]
			node.save_data[UiCategory] = UiEditorConst.EnumAddNodeCategory.keys()[node.ui_category]
			
			var ind := 0
			for layer : GraphNodeLayerInstr in node.layer_instr_ar:
	
				var data_key  
				
				if layer.body_data_key in EditorConst.DataKey.values():
					data_key = EditorConst.DataKey.keys()[layer.body_data_key]
				else:
					data_key = NullDataKey
				
				
				node.save_data[ind] = [
					UiEditorConst.EnumGraphNodeLayer.keys()[layer.title],
					EditorConst.BodyNode.keys()[layer.body_node],
					data_key,
					]
				ind += 1
		
			var er = ResourceSaver.save(node)
			if er == Error.OK:
				print("_Save graph_node_main_instr")
			else:
				push_error("_Save ERROR graph_node_main_instr")
	
	var all_baker_rule_ar := file_finder_system.GetArrayFromScriptAndDir(
		baker_rule_path, BakerRule
		)
	for node in all_baker_rule_ar:
		if node is BakerRule:
			
			node.save_data.clear()
			
			var ind := 0
			for step_rule : MakeStepRule in node.make_step_ar:
				
				node.save_data[ind] = [
				EditorConst.GraphNodeType.keys()[step_rule.graph_node_type],
				DataStepConst.Step_Type.keys()[step_rule.step_type],
				]
				ind += 1
				
			var er = ResourceSaver.save(node)
			if er == Error.OK:
				print("_Save all_baker_rule_ar")
			else:
				push_error("_Save ERROR all_baker_rule_ar")

@export_tool_button("load_ui_editor") var load_ui_editor = LoadUiData

const MaxLoadInd := 1000

const TitleInd := 0
const BodyInd := 1
const DataInd := 2

const StepGraphTypeInd := 0
const StepStepType := 1

func LoadUiData() -> void:
	var all_graph_node_main_instr_ar := file_finder_system.GetArrayFromScriptAndDir(
		graph_node_main_instr_path, GraphNodeMainInstr
		)
	
	for node in all_graph_node_main_instr_ar:
		if node is GraphNodeMainInstr:
			
			node.type = EditorConst.GraphNodeType[node.save_data[Type]]
			node.ui_category = UiEditorConst.EnumAddNodeCategory[node.save_data[UiCategory]]
			
			for ind in range(MaxLoadInd): ## Да, там с нуля)
				if ! node.save_data.has(ind):
					break
				
				if ! node.layer_instr_ar.size() > ind :
					push_warning("node.layer_instr_ar Not Has: ",ind)
					break
				
				var layer = node.layer_instr_ar[ind]
				if layer is GraphNodeLayerInstr:
					layer.title = UiEditorConst.EnumGraphNodeLayer[node.save_data[ind][TitleInd]]
					layer.body_node = EditorConst.BodyNode[node.save_data[ind][BodyInd]]
					layer.body_data_key = EditorConst.DataKey[node.save_data[ind][DataInd]]
			
			var er = ResourceSaver.save(node)
			if er == Error.OK:
				print("_Load GraphNodeMainInstr")
			else:
				push_error("_Load ERROR GraphNodeMainInstr")

	var all_baker_rule_ar := file_finder_system.GetArrayFromScriptAndDir(
		baker_rule_path, BakerRule
		)
	for node in all_baker_rule_ar:
		if node is BakerRule:
			for ind in range(MaxLoadInd): ## Да, там с нуля)
				if ! node.save_data.has(ind):
					break
				
				if ! node.make_step_ar.size() > ind :
					push_warning("node.make_step_ar Not Has: ",ind)
					break
				
				var make_step = node.make_step_ar[ind]
				if make_step is MakeStepRule:
					make_step.graph_node_type = EditorConst.GraphNodeType[node.save_data[ind][StepGraphTypeInd]]
					make_step.step_type = DataStepConst.Step_Type[node.save_data[ind][StepStepType]]
					
			var er = ResourceSaver.save(node)
			if er == Error.OK:
				print("_Load GraphNodeMainInstr BakerRule")
			else:
				push_error("_Load ERROR GraphNodeMainInstr BakerRule")

@export_group("pathes")
@export var graph_node_main_instr_path := "res://addons/LeEditor/Objects/Ui Node Instr/"
@export var baker_rule_path := "res://addons/LeEditor/Objects/Baker Rule/"
