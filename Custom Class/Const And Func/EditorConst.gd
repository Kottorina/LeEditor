@tool
extends Resource
class_name EditorConst

## !!!! EditorLeFileConst
const scene_metadata_file_id : int = 0
## !!!! EditorLeFileConst
const TechCategoryInEditorSaveData : String = "_Tech"
## !!!! EditorLeFileConst
const ImportLinkArrayLeFileId : int = 0

const ui_graph_node_direction_data_key := DataKey.FirstData ## Место Хранение Данных О Направлении
const ui_graph_node_start_data_key := DataKey.FirstData ## Место Хранение Данных О Имени Стартового Нода

enum DataKey {
Nothing,
FirstData,
SecondData,
ThirdData,
FourthData,
FifthData,
SixthData,
SeventhData, 
EighthData,
NinthData,
TenthData,
}

# Заголовок Нода Графа
enum GraphNodeType {

Empty, # Служебные, для отстувия нода при загрузке

Direction,
StartBakeEmpty,

DialogueStart,
DialogueLine,
DialogueChoise2,
DialogueChoise3,
DialogueChoise4,
DialogueChoise5,
DialogueSetting,
DialogueToTool,
Dialogue0,
Dialogue1,
Dialogue2,
Dialogue3,
Dialogue4,
Dialogue5,

MakeStepLink,
MakeImportLink,

v0,
v1,
v2,
v3,
v4,
v5,

MainControllerReady,
MainController1,
MainController2,
MainController3,
MainController4,
MainController5,

AudioStart,
a1,
a2,
a3,
a4,
a5,
a6,
a7,
a8,
a9,

VariablePlus,
VariableMinus,
VariableDivision,
VariableMultiplication,
VariableSet,
VariableSetOrLoad,
Variable0,
Variable1,
Variable2,
Variable3,
Variable4,
VariableGreater,
VariableLess,
VariableEqual,
VariableNotEqual,

SignalEmit,
SignalAwait,
SignalAwaitTime,
Signal1,

Cutscene2DStartCutscene,
Cutscene2DEndCutscene,
Cutscene2DCreateObject,
Cutscene2DDeleteObject,
Cutscene2DChangePositionObject,
Cutscene2DChangeGlobalPositionObject,
Cutscene2DChangeTransparentObject,
Cutscene2DChangeSizeObject,
Cutscene2DSetBackground,
Cutscene2DChangeRotationObject,
Cutscene2D1,
Cutscene2D2,
Cutscene2D3,
Cutscene2D4,
Cutscene2D5,
Cutscene2D6,
Cutscene2D7,

}

enum ConnectorType {
ToolTech, # Служебный

Tool,Dialogue,Audio 
}
const ConnectorColor : Dictionary = {
ConnectorType.ToolTech : Color.LIGHT_SLATE_GRAY,

ConnectorType.Tool : Color.WHITE,
ConnectorType.Audio : Color.AQUA,
ConnectorType.Dialogue : Color.RED,
}
const ConnectorValue : Dictionary = {
ConnectorType.ToolTech : 0,

ConnectorType.Tool : 1,
ConnectorType.Audio : 2,
ConnectorType.Dialogue : 3,
}

enum BodyNode {
Label_,SpinBox_,TextEdit_,CheckBox_,OptionButton_,SpinBoxFloat_,

Vector2Int,Vector2Float, ProgressHundred

}

enum Direction {
omnidir,forward, backward
}

enum UiDirection {
omnidir,right, left
}

enum EnumImportFileGroup {
Nothing,
Art, Audio
}


#enum GraphNodeType {
#MAKE_ROOM, ENTER_LOCATION,
#
#CON_PL,RND_FORK,ROOL_RND_FORK_SET,ROOL_RND_DECO_TILE,MAKE_LOCATION,
#
#START_GENER,TOOL_CROSSROAD,
#
#DIALOGUE_START, DIALOGUE_NODE,END_DIALOGUE,DIALOGUE_CHOISE,DIALOGUE_CON,
#DIALOGUE_SETTING,DIALOGUE_EMIT_SIGNAL,DIALOGUE_AWAIT_SIGNAL,NEXT_DIALOGUE,
#DILOGUE_TO_TOOl
#
#,MAKE_AUDIO,START_AUDIO,AUDIO_TIMER,AUDIO_END,AUDIO_CROSSROAD,AUDIO_SETTING_LOOP,
#AUDIO_TO_TOOL
#}
