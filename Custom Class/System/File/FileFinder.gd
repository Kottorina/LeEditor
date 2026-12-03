@tool
extends EditorSystem
class_name FileFinder

func GetArrayFromScriptAndDir( path : String, find_script : Script ) -> Array:
	var return_ar : Array = []
	var file_ar : Array[Resource] = GetFilesFromPathRecurs(path)
	for file in file_ar:
		if file.get_script() == find_script:
			return_ar.append(file)
	return return_ar

func GetFilesFromPathRecurs( path : String) ->  Array[Resource]:
	var dir = DirAccess.open(path)
	if !dir:
		return []
	
	var file_ar : Array[Resource] = []
	
	for file_name in dir.get_files():
		var file = load(path.path_join(file_name))
		if ! file:
			push_warning("file Is Null, Path: ",path.path_join(file_name))
			continue 
		file.resource_name = file_name.trim_suffix(".tres")
		file_ar.append(file)
	
	for dir_path in dir.get_directories():
		var new_path = path.path_join(dir_path)
		var deep_file_ar : Array[Resource] = GetFilesFromPathRecurs(new_path)
		file_ar.append_array(deep_file_ar)
	
	return file_ar
