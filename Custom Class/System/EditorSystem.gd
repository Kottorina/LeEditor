extends Node
class_name EditorSystem

var free_id := NullId
## Выдает Новые Числа Начиная С Нуля
func GetFreeId() -> int:
	free_id += 1
	return free_id
## Сбрасывает Внутренний Счетчик В GetFreeId
func ResetFreeId() -> void:
	free_id = NullId

const NullId = -1

const StartBake_F : String = "StartBake"
const StartLoadSave_F : String = "StartLoadSave"
const GetSaveContainer_F : String = "GetSaveContainer"
