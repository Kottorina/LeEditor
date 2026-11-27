extends ImportPathBaker
class_name ImportArt

func GetGroup( path : String ) -> EditorConst.EnumImportFileGroup:
	return EditorConst.EnumImportFileGroup.Art

func IsvalidPath( path : String ) -> bool:
	var extension = path.get_extension()
	if extension == Jpg or extension == Jpeg or extension == Png: 
		return true
	return false

func ConvertedPathToData( path : String) -> Variant:
	if ! IsvalidPath(path):
		return
	var godo_art := Image.new()
	godo_art.resource_name = path.get_file().get_basename()
	var error := godo_art.load(path)
	if error != OK:
		push_error("ConvertedPathToData:",str(error))
		return
	return godo_art
