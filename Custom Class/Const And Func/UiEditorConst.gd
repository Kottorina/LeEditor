@tool
extends EditorConst
class_name UiEditorConst

# /
const Empty : String = "Is Empty"

const Save : String = "Save"
const Open : String = "Open"
const File : String = "File"

const Export : String = "Export"
const FileExport : String = "Export"
const Import : String = "Import"
const FileImport : String = "Import"
const StartExport : String = "Start Export"
const ExportIsRecursiveLink : String = "Is Recursive Link"

const IsQuickExport : String = "Is Quick Export"
const AutoExport : String = "Is Auto Export"

const CurentLayer : String = "Layer: " 

const CurrentScene : String = "Scene: "
const AddSceneBut : String = "Add New Scene"
const DelSceneBut : String = "Del Scene"
const RenameSceneBut : String = "Rename Scene"

## //
const AddNode : String = "AddNode:"
const CopyNode : String = "CopyNode"
const DelNode : String = "DelNode"

# /

# Категория Нода В Ui
enum EnumAddNodeCategory {
Tool,
Dialogue,
Audio,
Cutscene2d, 
MainController,
Match,
Logic,
Link


}
const UiAddNodeCategory : Dictionary = {
EnumAddNodeCategory.Tool : "Tool:",
EnumAddNodeCategory.Dialogue : "Dialogue",
EnumAddNodeCategory.Audio : "Audio",

EnumAddNodeCategory.MainController : "MainController: ",
EnumAddNodeCategory.Match : "Match: ",
EnumAddNodeCategory.Logic : "Logic: ",
EnumAddNodeCategory.Link : "Link: ",
}

# Title Самого EditorGraphNode
const UiGraphNodeMainTitle : Dictionary = {
GraphNodeType.Empty : "Empty!",

GraphNodeType.Direction : "Direction",

GraphNodeType.StartBakeEmpty : "Start Empty Bake",

GraphNodeType.DialogueStart : "Dialogue Start",
GraphNodeType.DialogueLine : "Dialogue Line",
GraphNodeType.DialogueChoise2 : "Dialogue Choise 2" ,
GraphNodeType.DialogueChoise3 : "Dialogue Choise 3" ,
GraphNodeType.DialogueChoise4 : "Dialogue Choise 4" ,
GraphNodeType.DialogueChoise5 : "Dialogue Choise 5" ,
GraphNodeType.DialogueSetting : "Dialogue Setting" ,
GraphNodeType.DialogueToTool : "Dialogue To Tool" ,

GraphNodeType.MakeStepLink : "Make Step Link For:",

GraphNodeType.MainControllerReady : "Main Controller Ready",

GraphNodeType.AudioStart : "Audio Start",

GraphNodeType.VariablePlus : "Plus",
GraphNodeType.VariableMinus : "Minus",
GraphNodeType.VariableDivision : "Division",
GraphNodeType.VariableMultiplication : "Multiplication",
GraphNodeType.VariableSet : "Set",
GraphNodeType.VariableSetOrLoad : "Set Or Load",

GraphNodeType.VariableGreater : "Greater",
GraphNodeType.VariableLess : "Less",
GraphNodeType.VariableEqual : "Equal",
GraphNodeType.VariableNotEqual : "Not Equal",

}

# Title Слоя EditorGraphNode
enum EnumGraphNodeLayer {
ToolConnector,AudioConnector,DialogueConnector,

DialogueDirection,
DialogueCharacter, DialogueLine, DialogueChoiseLine,
q1,
q2,
q3,
q4,
q5,
q6,
q7,
q8,
q9,
Plus,
Minus,
Multiplication,
Division,
Variable,
Value,
Set,
Greater,
Less,
Equal,
NotEqual,
}
const UiGraphNodeLayer : Dictionary = {
EnumGraphNodeLayer.ToolConnector : "Tool Connector",

EnumGraphNodeLayer.AudioConnector : "Audio Connector",
EnumGraphNodeLayer.DialogueConnector : "Dialogue Connector",

EnumGraphNodeLayer.DialogueDirection : "",
EnumGraphNodeLayer.DialogueCharacter : "Dialogue Character",
EnumGraphNodeLayer.DialogueLine : "Dialogue Line",
EnumGraphNodeLayer.DialogueChoiseLine : "Dialogue Choise Line",

EnumGraphNodeLayer.Plus : "Plus",
EnumGraphNodeLayer.Minus : "Minus",
EnumGraphNodeLayer.Multiplication : "Multiplication",
EnumGraphNodeLayer.Division : "Division",
EnumGraphNodeLayer.Set : "Set: ",

EnumGraphNodeLayer.Variable : "Variable: ",
EnumGraphNodeLayer.Value : "Value: ",

EnumGraphNodeLayer.Greater : "Greater",
EnumGraphNodeLayer.Less : "Less",
EnumGraphNodeLayer.Equal : "Equal",
EnumGraphNodeLayer.NotEqual : "Not Equal",

}

enum OptionButtonCategoryEnum {
Nothing,
LocalGlobalVariable,
Direction,
}


const UiSplitChar : String = "/" ## "/" Разделители Для OptionButton
## // 

const Del : String = "Del"
const Copy : String = "Copy"
