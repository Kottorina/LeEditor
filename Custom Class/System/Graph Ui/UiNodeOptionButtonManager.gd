extends EditorSystem
class_name UiNodeOptionButtonManager

@export_group("System")
@export var main_editor : MainEditor

func StartBake() -> void:
	if ! main_editor:
		push_error("StartBake ERROR")
		return
	
	for category in VariableSpaceConst.SpaceEnum.values():
		var base_data_ar : Array[String]
		category_to_array_dict[category] = base_data_ar
	
	for dir_str in EditorConst.UiDirection.keys():
		category_to_array_dict[
		UiEditorConst.OptionButtonCategoryEnum.Direction
		].append(dir_str)
	
	if ! main_editor.main_router.LoadScene.is_connected(LoadScene):
		main_editor.main_router.LoadScene.connect(LoadScene)
	
	if ! main_editor.main_router.AppendVariableCont.is_connected(
		AppendVariableCont
		):
		main_editor.main_router.AppendVariableCont.connect(
			AppendVariableCont
			)
	if ! main_editor.main_router.EraseVariableCont.is_connected(
		EraseVariableCont
		):
		main_editor.main_router.EraseVariableCont.connect(
			EraseVariableCont
			)

func GetCategoryFromSpaceEmum( space_enum : VariableSpaceConst.SpaceEnum ) -> int:
	
	var cetegory := NullIndex
	
	match space_enum:
		VariableSpaceConst.SpaceEnum.VariableLocal:
			cetegory = UiEditorConst.OptionButtonCategoryEnum.LocalGlobalVariable
		VariableSpaceConst.SpaceEnum.VariableGlobal:
			cetegory = UiEditorConst.OptionButtonCategoryEnum.LocalGlobalVariable
		VariableSpaceConst.SpaceEnum.SignalLocal:
			cetegory = UiEditorConst.OptionButtonCategoryEnum.LocalGlobalSignal
		VariableSpaceConst.SpaceEnum.SignalGlobal:
			cetegory = UiEditorConst.OptionButtonCategoryEnum.LocalGlobalSignal
	
	return cetegory
	

func AppendVariableCont( variable_cont : VariableCont ) -> void:
	#print(variable)
	var cetegory := GetCategoryFromSpaceEmum(variable_cont.space_enum)
	if cetegory == NullIndex:
		push_error("Return NullVariableArray")
		return 
	
	if not category_to_array_dict.has(
		cetegory
		):
		push_error("category_to_array_dict Not Has ",cetegory)
		return 
	
	var variable_ar = category_to_array_dict[cetegory]
	if variable_ar.has(variable_cont.variable_text):
		push_error("variable_ar Has (variable_cont.variable_text)")
		return
	
	variable_ar.append(variable_cont.variable_text)
	
	UpdateOptionButtonFromCategory(cetegory)

func EraseVariableCont( variable_cont : VariableCont ) -> void:
	#print(variable)
	var cetegory := GetCategoryFromSpaceEmum(variable_cont.space_enum)
	if cetegory == NullIndex:
		push_error("Return NullVariableArray")
		return 
	
	if not category_to_array_dict.has(
		cetegory
		):
		push_error("category_to_array_dict Not Has ",cetegory)
		return 
	
	var variable_ar = category_to_array_dict[cetegory]
	variable_ar.erase(variable_cont.variable_text)
	
	UpdateOptionButtonFromCategory(cetegory)

func UpdateOptionButtonFromCategory( category : UiEditorConst.OptionButtonCategoryEnum ) -> void:
	
	if ! category_to_option_button_array_dict.has(category):
		#push_warning("category_to_option_button_array_dict Not Has category")
		return
	
	for option_button : OptionButton in category_to_option_button_array_dict[
		category
		]:
		
		var ind_option_button := option_button.get_selected()
		
		var buffer : String
		if ind_option_button != NullIndex:
			buffer = option_button.get_item_text(ind_option_button)
		
		if ! category_to_array_dict.has(category):
			push_error("category_to_array_dict Not Has category")
			return
		
		var item_ar : Array[String] = category_to_array_dict[
			category
			]
		
		option_button.clear()
		for item in item_ar:
			option_button.add_item(item)
		
		var ind := item_ar.find(buffer)
		option_button.select(ind)
		

func LoadScene( scene : LeFile ) -> void:
	option_button_to_array_dict.clear()

const NULL_ITEM_AR : Array[String] = []

func GetItemArrayFromCategory( category : UiEditorConst.OptionButtonCategoryEnum ) -> Array[String]:
	if not category_to_array_dict.has(
		category
		):
		push_error("category_to_array_dict Not Has ",category)
		return NULL_ITEM_AR
	
	var variable_ar = category_to_array_dict[category]
	return variable_ar

## UiEditorConst.OptionButtonCategoryEnum -> Array[String]
var category_to_array_dict : Dictionary

## OptionButton -> Array[String]
var option_button_to_array_dict : Dictionary
## OptionButton -> UiEditorConst.OptionButtonCategoryEnum
var option_button_to_category_dict : Dictionary
## UiEditorConst.OptionButtonCategoryEnum -> OptionButton
var category_to_option_button_array_dict : Dictionary

func GetOptionButtonFromCategory( category : UiEditorConst.OptionButtonCategoryEnum ) -> OptionButton:
	var option_button := OptionButton.new()
	
	var item_ar := GetItemArrayFromCategory( category )
	
	for item in item_ar:
		option_button.add_item(item)
	
	## Регистрация В Списке
	option_button_to_array_dict[option_button] = item_ar
	
	option_button_to_category_dict[option_button] = category
	
	if category_to_option_button_array_dict.has(category):
		category_to_option_button_array_dict[category].append(option_button) 
	else:
		category_to_option_button_array_dict[category] = [option_button] 
	
	return option_button

func DelOptionButton( option_button : OptionButton ) -> void:
	option_button_to_array_dict.erase(option_button)
	
	var category = option_button_to_category_dict[option_button]
	option_button_to_category_dict.erase(option_button)
	
	category_to_option_button_array_dict[category].erase(option_button)

const NullIndex := -1
const NotValid := false
func GetIndexFromData( data : Variant, option_button : OptionButton ) -> int:
	
	if IsValidData(data) == NotValid:
		#push_warning("Not Valid: ",data)
		return NullIndex
	
	if ! option_button_to_array_dict.has(option_button):
		push_warning("option_button_to_array_dict Not Has option_button")
		return NullIndex
	
	var valid_data_ar : Array[String] = option_button_to_array_dict[option_button]
	if ! valid_data_ar:
		push_warning("valid_data_ar Is Null")
		return NullIndex
	
	var ind := valid_data_ar.find(data)
	#print(ind," ",valid_data_ar)
	
	return ind

func IsValidData( data : Variant ) -> bool:
	if data == null:
		#push_warning("data is Null: ",data)
		return false
	if not data is String:
		push_warning("data Is Not String: ",data)
		return false
	return true

		#active_node = OptionButton.new()
				#
				#
				#layer
				#
				#if layer.preset_data != UiEditorConst.EnumPresetData.Nothing:
					#if UiEditorConst.UiPresetData.has(layer.preset_data):
						#for str in UiEditorConst.UiPresetData[layer.preset_data].split(UiEditorConst.UiSplitChar):
							#active_node.add_item(str)
