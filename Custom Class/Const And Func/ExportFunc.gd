extends Resource
class_name ExportFunc

func FromMetadataToInstructionKey( layer : String, object_id : int, link_name : String ) -> String:
	var instruction_key : String = str(
		layer, UiEditorConst.UiSplitChar,
		object_id, UiEditorConst.UiSplitChar,
		link_name
		)
	
	return instruction_key

const SplitCount : int = 3

const DataKeyInd : int = 0
const IdObjInd : int = 1
const LinkNameInd : int = 2
func FromInstructionKeyToMetadata( instruction_key : String ) -> ExportLink:
	var export_link := ExportLink.new()
	
	var ar = instruction_key.split(UiEditorConst.UiSplitChar)
	if ar.size() == SplitCount:
		export_link.data_key = ar[DataKeyInd]
		export_link.id_obj = ar[IdObjInd]
		export_link.link_name = ar[LinkNameInd]
		return export_link
	push_error("Is Not Link Instrruction KEy")
	return export_link

func FromExportLinkToToInstructionKey(export_link : ExportLink) -> String:
	var arg := [
		export_link.data_key,
		export_link.id_obj,
		export_link.link_name
	]
	var instruction_key := UiEditorConst.UiSplitChar.join(arg)
	return instruction_key
