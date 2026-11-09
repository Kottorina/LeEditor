extends SplitContainer

@export var main_edit : MainEditor

func StartBake() -> void:
	if !  drag_ended.is_connected(NewSplitSize):
		drag_ended.connect(NewSplitSize)
		
	var load_split_offset : int = main_edit.GetSettingValue(EditorSetting.MainSplitOffest)
	if load_split_offset:
		split_offset = load_split_offset

func NewSplitSize() -> void:
	
	if ! main_edit:
		push_error("NewSplitSize ERROR")
		return
	main_edit.SetSettingValue(EditorSetting.MainSplitOffest,split_offset)
	
