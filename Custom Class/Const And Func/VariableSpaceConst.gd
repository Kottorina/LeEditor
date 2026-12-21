extends Node
class_name VariableSpaceConst

const UiLocalVariableName := 'Local'
const UiGlobalVariableName := 'Global'
const UiEnterButtonText := "Enter"
const UiUpButton := "↑"
const UiDownButton := "↓"
const UiDelButton := "X"


const UiVariableExists := "Variable Exists!"

const NullContainerId := -1
const NullText := ""

enum SpaceEnum {
Local, 
Global
}

const SpaceDict := {
SpaceEnum.Local : UiLocalVariableName,
SpaceEnum.Global : UiGlobalVariableName,
}
