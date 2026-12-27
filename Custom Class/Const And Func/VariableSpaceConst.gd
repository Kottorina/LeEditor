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
VariableLocal, 
VariableGlobal,
SignalLocal,
SignalGlobal,
}

const SpaceDict := {
SpaceEnum.VariableLocal : 'Variable Local',
SpaceEnum.VariableGlobal : 'Variable Global',
SpaceEnum.SignalLocal : "Signal Local",
SpaceEnum.SignalGlobal : "Signal Global",
}
