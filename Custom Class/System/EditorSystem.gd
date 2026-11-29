extends Node
class_name EditorSystem

var free_id := 0
func GetFreeId() -> int:
	free_id += 1
	return free_id

func ResetFreeId() -> void:
	free_id = 0

const NullId = -1

const StartBake_F : String = "StartBake"
const StartLoadSave_F : String = "StartLoadSave"
const GetSaveContainer_F : String = "GetSaveContainer"
