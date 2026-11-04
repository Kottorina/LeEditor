extends Resource
class_name ExportLink

var data_key : String 
var id_obj : int
var link_name : String

func GetDataObjKey() -> String:
	return str(data_key,id_obj)
