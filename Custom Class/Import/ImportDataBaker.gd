extends EditorSystem
class_name ImportDataBaker

@export var ImportPathBakers_ar : Array[ImportPathBaker]

func IsValidLink( path : String ) -> bool:
	
	for import_system : Node in ImportPathBakers_ar:
		if import_system: 
			var cal := Callable(import_system,ImportPathBaker.F_IsValidPath)
			if cal.is_valid():
				var is_valid = cal.call( path ) 
				if not is_valid is bool:
					push_error("is_valid Is Not bool")
					return false
				if is_valid == true:
					return true
			else:
				print(import_system.name," Dont Have Func ",ImportPathBaker.F_IsValidPath)
	return false

func GetConverData( path : String) -> Variant:
	for import_system : Node in ImportPathBakers_ar:
		if import_system: 
			var cal := Callable(import_system,ImportPathBaker.F_ConvertedPathToData)
			if cal.is_valid():
				var data = cal.call( path ) 
				if data:
					return data
			else:
				print(import_system.name," Dont Have Func ",ImportPathBaker.F_ConvertedPathToData)
	push_error("Convert ERROR")
	return null

func GetGroup( path  : String ) -> EditorConst.EnumImportFileGroup:
	for import_system : Node in ImportPathBakers_ar:
		if import_system: 
			var cal := Callable(import_system,ImportPathBaker.F_IsValidPath)
			if cal.is_valid():
				var is_valid = cal.call( path ) 
				if not is_valid is bool:
					push_error("is_valid Is Not bool")
					return EditorConst.EnumImportFileGroup.Nothing
				if is_valid == true:
					var group_cal := Callable(import_system,ImportPathBaker.F_GetGroup)
					if group_cal.is_valid():
						var group = group_cal.call( path ) 
						if not group is EditorConst.EnumImportFileGroup:
							push_error("is_valid Is EditorConst.EnumImportFileGroup")
							return EditorConst.EnumImportFileGroup.Nothing
						return group
					else:
						print(import_system.name," Dont Have Func ",ImportPathBaker.F_GetGroup)
	return EditorConst.EnumImportFileGroup.Nothing
