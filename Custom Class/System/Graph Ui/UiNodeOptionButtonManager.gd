extends EditorSystem
class_name UiNodeOptionButtonManager

@export_group("System")
@export var main_editor : MainEditor

func StartBake() -> void:
	if ! main_editor:
		push_error("StartBake ERROR")
		return
	
	for dir_str in EditorConst.UiDirection.keys():
		item_ar_direction.append(dir_str)
	category_to_array_dict[
		UiEditorConst.OptionButtonCategoryEnum.Direction
		] = item_ar_direction
	category_to_array_dict[
		UiEditorConst.OptionButtonCategoryEnum.LocalGlobalVariable
		]= item_ar_local_global
	
	if ! main_editor.main_router.LoadScene.is_connected(LoadScene):
		main_editor.main_router.LoadScene.connect(LoadScene)
	
	if ! main_editor.main_router.AppendLocalGlobalVariable.is_connected(
		AppendLocalGlobalVariable
		):
		main_editor.main_router.AppendLocalGlobalVariable.connect(
			AppendLocalGlobalVariable
			)
	if ! main_editor.main_router.EraseLocalGlobalVariable.is_connected(
		EraseLocalGlobalVariable
		):
		main_editor.main_router.EraseLocalGlobalVariable.connect(
			EraseLocalGlobalVariable
			)



func AppendLocalGlobalVariable( variable : String ) -> void:
	#print(variable)
	item_ar_local_global.append(variable)
	UpdateOptionButtonFromCategory(UiEditorConst.OptionButtonCategoryEnum.LocalGlobalVariable)
func EraseLocalGlobalVariable( variable : String ) -> void:
	#print(variable)
	item_ar_local_global.erase(variable)
	UpdateOptionButtonFromCategory(UiEditorConst.OptionButtonCategoryEnum.LocalGlobalVariable)

func UpdateOptionButtonFromCategory( category : UiEditorConst.OptionButtonCategoryEnum ) -> void:
	
	if ! category_to_option_button_array_dict.has(category):
		#push_warning("category_to_option_button_array_dict Not Has category")
		return
	
	for option_button : OptionButton in category_to_option_button_array_dict[
		category
		]:
		var buffer := option_button.get_item_text(option_button.get_selected())
		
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

var item_ar_null : Array[String]
var item_ar_direction : Array[String]
var item_ar_local_global : Array[String]

func GetItemArrayFromCategory( category : UiEditorConst.OptionButtonCategoryEnum ) -> Array[String]:
	
	match category:
		UiEditorConst.OptionButtonCategoryEnum.Nothing:
			return item_ar_null
		UiEditorConst.OptionButtonCategoryEnum.LocalGlobalVariable:
			return item_ar_local_global
		UiEditorConst.OptionButtonCategoryEnum.Direction:
			return item_ar_direction
		_:
			push_warning("category ERROR: ",category)
			return item_ar_null
	
	return item_ar_null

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
