extends Resource
class_name BakerRule

@export var start_node_preset : GraphNodeMainInstr
func GetStartInstructionKey() -> String:
	if start_node_preset:
		return start_node_preset.resource_path.get_file().get_basename()
	push_error("start_node_preset Is Null")
	return UiEditorConst.Empty

@export var make_step_ar : Array[MakeStepRule]

@export_group("Save")
@export var save_data : Dictionary
