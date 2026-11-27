extends ImportPathBaker
class_name ImportAudio

func GetGroup( path : String ) -> EditorConst.EnumImportFileGroup:
	return EditorConst.EnumImportFileGroup.Audio

func IsvalidPath( path : String ) -> bool:
	var extension = path.get_extension()
	if extension == Mp3: 
		return true
	return false

func ConvertedPathToData( path : String) -> Variant:
	if ! IsvalidPath(path):
		return
	var godo_audio := AudioStreamMP3.new()
	var file := FileAccess.open(path, FileAccess.READ)
	if ! file:
		push_error(path," : File Is Null")
		return
	godo_audio.resource_name = path.get_file().get_basename()
	godo_audio.data = file.get_buffer(file.get_length())
	return godo_audio
