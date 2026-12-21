extends Window
class_name ExportWindow

@export_group("Ui")

@export var title_label : Label
@export var final_export_button : Button

@export var is_recursive_link_check : CheckBox

@export var LinkContainer : Container

signal ExportPressed 

func StartBake() -> void:
	if ! title_label or ! final_export_button or ! is_recursive_link_check:
		push_error("StartBake ERROR")
		return
	
	Clear()
	
	title_label.text = UiEditorConst.Export
	final_export_button.text = UiEditorConst.StartExport
	
	is_recursive_link_check.text = UiEditorConst.ExportIsRecursiveLink

	if ! final_export_button.pressed.is_connected(Export):
		final_export_button.pressed.connect(Export)

	if ! close_requested.is_connected(CloseSelf):
		close_requested.connect(CloseSelf)

func Export() -> void:
	
	var export_link_ar : Array[ExportLink]
	for check_box in checkbox_to_link_dict.keys():
		if check_box is CheckBox:
			if check_box.button_pressed == ChecBoxPressedTrue:
				var link = checkbox_to_link_dict[check_box]
				if link is ExportLink:
					export_link_ar.append(link)
	
	ExportPressed.emit(export_link_ar)
	hide()


var checkbox_to_link_dict : Dictionary

func Clear() -> void:
	checkbox_to_link_dict.clear()
	name_to_containtainer.clear()
	for child in LinkContainer.get_children():
		child.queue_free()

func MakeUi( link : ExportLink ) -> void:
	
	show()
	
	var h_cont := HBoxContainer.new()
	var label_name := Label.new()
	var check_box := CheckBox.new()
	
	label_name.text = link.link_name
	label_name.size_flags_horizontal = Control.SIZE_EXPAND
	check_box.button_pressed = DefaultChecBoxPressed
	
	var container = GetContainerFromName(link.data_key)
	if ! container:
		push_error("GetContainerFromName: ERROR")
		return
	
	container.add_child(h_cont)
	h_cont.add_child(label_name)
	h_cont.add_child(check_box)
	
	checkbox_to_link_dict[check_box] = link

var name_to_containtainer : Dictionary
func GetContainerFromName( key_name : String ) -> Container:
	
	if ! LinkContainer:
		push_error("GetContainerFromName: ERROR")
		return
	
	if name_to_containtainer.has(key_name):
		return name_to_containtainer[key_name]
	
	var container_name_label := Label.new()
	container_name_label.text = key_name
	container_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	var new_container := VBoxContainer.new()
	new_container.add_child(container_name_label)
	
	LinkContainer.add_child(new_container)
	name_to_containtainer[key_name] = new_container
	return new_container

const DefaultChecBoxPressed := false
const ChecBoxPressedTrue := true

func CloseSelf() -> void:
	ExportPressed.emit()
	hide()
