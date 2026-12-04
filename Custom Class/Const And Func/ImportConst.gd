extends Resource
class_name ImportConst

const ImportDir := "_Import"

const NullPath := ""

func GetImportPath( base_path : String ) -> String:
	if ! base_path:
		push_error("base_path Is Null")
		return NullPath
	var save_name := UiEditorConst.FileImport + base_path.get_file()
	var new_path = base_path.get_base_dir() + UiEditorConst.UiSplitChar + save_name
	if new_path == base_path:
		push_error("new_path == base_path")
		return NullPath
	return new_path
