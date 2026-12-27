extends EditorSystem
class_name ExportDataSystem 

@export_group("System")
@export var main_editor : MainEditor
@export var scene_manager : SceneManager
@export var ui_node_manager : UiNodeManager
@export var export_save : ExportSave

@export_group("Ui")
@export var export_window : ExportWindow

const F_Export : String = "Export"

var layer_ar : Array[EditorLayer] 
var baker_rule_ar_libarary : Array[BakerRule]
func StartBake() -> void:
	if ! main_editor:
		push_error("Export ERROR")
		return 
	
	var pre_layer_ar = main_editor.GetArEditorlayers()
	for layer in pre_layer_ar:
		if ! layer is EditorLayer:
			push_error("layer Is Not EditorLayer")
			return
		layer_ar.append(layer)
		
	var baker_rule_library := main_editor.GetArBakerRule()
	for baker_rule in baker_rule_library:
		if ! baker_rule is BakerRule:
			push_error("baker_rule Is Not BakerRule")
			return
		baker_rule_ar_libarary.append(baker_rule)
	

func Export() -> void:
	if ! scene_manager or ! main_editor or ! export_window or ! export_save:
		push_error("Export ERROR")
		return 
	
	if ! main_editor.GetActualEditorSave():
		push_error("GetActualEditorSave Is Null")
		return
	
	print("_Export Curent Scene")
	
	var start_link_ar : Array[ExportLink]
	
	if main_editor.GetSettingValue(SettingData.name_is_quick_export):
		start_link_ar.append_array(scene_manager.GetCurentExportLink())
	else:
		export_window.Clear()
		var curent_save = main_editor.GetActualEditorSave()
		var scene_metadata_ar = curent_save.FindFile(LeScenesMetadataFile)
		
		for scene_metadata in scene_metadata_ar:
			if scene_metadata is LeScenesMetadataFile:
				
				for id_obj in scene_metadata.scene_import.keys():
					
					for link_name in scene_metadata.scene_import[id_obj]:
						
						var export_link := ExportLink.new()
						export_link.data_key = scene_metadata.layer_data_key
						export_link.id_obj = id_obj
						export_link.link_name = link_name
						
						export_window.MakeUi(export_link)
		var resoult = await export_window.ExportPressed
		if ! resoult:
			push_warning("resoult Is Null")
			return
		start_link_ar = resoult 
		
	
	if start_link_ar.is_empty():
		push_error("Export Error: start_link_ar Is Empty")
		return
	
	var export_le_file_system : LeFileSystem = MakeImportData(start_link_ar)
	if ! export_le_file_system:
		push_error("export_le_file_system Is Null")
		return
	export_save.SaveExportData(export_le_file_system)

func IndexingInstructionKey() -> Dictionary:
	
	var instruction_key_to_ind : Dictionary
	
	if ! main_editor:
		push_error("Export ERROR")
		return instruction_key_to_ind
	
	var curent_save = main_editor.GetActualEditorSave()
	var scene_metadata_ar = curent_save.FindFile(LeScenesMetadataFile)
	
	var export_func := ExportFunc.new()
	
	var ind := NullId
	for scene_metadata in scene_metadata_ar:
		if scene_metadata is LeScenesMetadataFile:
				
			for id_obj in scene_metadata.scene_import.keys():
					
				for link_name in scene_metadata.scene_import[id_obj]:
					
					instruction_key_to_ind[export_func.FromMetadataToInstructionKey(
						scene_metadata.layer_data_key,
						id_obj,
						link_name
						)] = ind
					
					ind += 1
					
	return instruction_key_to_ind

func MakeImportData(start_link_ar : Array[ExportLink]) -> LeFileSystem: # Пока вопрос о выводе
	
	var export_file_system := LeFileSystem.new()
	
	if ! main_editor:
		push_error("Export ERROR")
		return export_file_system

	var curent_save = main_editor.GetActualEditorSave()
	if ! curent_save:
		push_error("curent_save Is Null")
		return export_file_system
	
	var import_le_file_system : LeFileSystem
	var import_func := ImportConst.new()
	var load_path = import_func.GetImportPath(main_editor.GetActulaSavePath())
	if ResourceLoader.exists(load_path):
		var load_data = load(load_path)
		if load_data is LeFileSystem:
			import_le_file_system = load_data
	
	var link_instruction_key_to_ind := IndexingInstructionKey()
	
	var free_link : Array[ExportLink] = start_link_ar
	var occupied_link : Array[ExportLink]
	
	var ready_link : Array[ExportLink]
	
	var import_path_ar : Array[LePathFile]
	
	export_file_system.AddObjInArray(
		ExportConst.DataContainerDir,
		LeFile.new(),
		ExportConst.MainDataContainerId)
	
	var export_func := ExportFunc.new()
	
	while ! free_link.is_empty():
		
		var curent_link = free_link.pop_back()
		occupied_link.append(curent_link)
		
		var curent_baker : BakerRule = FromDataKeyToBakerRule(curent_link.data_key)
		var file_scene : LeSceneFile = curent_save.GetObjectFromId(curent_link.data_key,curent_link.id_obj)
		if ! file_scene:
			push_error("obj Is Null: ",curent_link.data_key," ",curent_link.id_obj)
			return export_file_system
		
		var full_link := file_scene.full_link
		var start_graph_node_data : GraphNodeData
		
		for graph_node_data in full_link.keys():
			if graph_node_data is GraphNodeData:
				if graph_node_data.instruction_key == curent_baker.GetStartInstructionKey():
					if graph_node_data.GetData(EditorConst.DataKey.FirstData) == curent_link.link_name:
						start_graph_node_data = graph_node_data
						break
		
		if ! start_graph_node_data:
			push_error("start_graph_node_data Is Null")
			return
		
		var is_ready := start_graph_node_data.GetData(EditorConst.DataKey.SecondData)
		if is_ready != null:
			if is_ready is bool:
				if is_ready == true:
					ready_link.append(curent_link)
		
		var new_bake_data_container = BakeFullLink(
			start_graph_node_data, full_link, 
			curent_baker,
			link_instruction_key_to_ind
			)
		
		for link in new_bake_data_container.new_link_ar:
			if IsExportLinkUnic(free_link, link) and IsExportLinkUnic(occupied_link, link):
				## А ТАКЖЕ ПРОВЕРКА ПО UI
				free_link.append(link) 
		
		var main_data_container_file = export_file_system.GetObjectFromId(
			ExportConst.DataContainerDir,
			ExportConst.MainDataContainerId
			)
		
		if ! main_data_container_file:
			push_error("main_data_container_file Is Null")
			return
		
		if ! main_data_container_file.data:
			main_data_container_file.data = {} 
		
		main_data_container_file.data[
			link_instruction_key_to_ind[
				export_func.FromExportLinkToToInstructionKey(curent_link)
					]
			] = new_bake_data_container.data_container
		
		export_file_system.AddObjInArray(
			ExportConst.DataContainerDir,
			main_data_container_file,
			ExportConst.MainDataContainerId,
			true
			)
		
		for import_link : LePathFile in new_bake_data_container.new_import_path_ar:
			if IsLePathToFileUnic(import_path_ar,import_link) == true:
				if ! import_le_file_system:
					push_error("import_le_file_system Is Null")
					return export_file_system
				import_path_ar.append(import_link)
				
				var import_le_file = import_le_file_system.GetObjectFromId(
					import_link.data_key,
					import_link.file_id
					)
				if ! import_le_file:
					push_error("import_le_file Is Null")
					return export_file_system
				
				export_file_system.AddObjInArray(
					import_link.data_key,
					import_le_file,
					import_link.file_id
					)
	
	var metadata_all_link_file := LeFile.new()
	
	var link_to_ind : Dictionary
	for link in occupied_link:
		var instruction_key = export_func.FromExportLinkToToInstructionKey(link)
		
		if ! link_instruction_key_to_ind.has(instruction_key):
			push_error("link_instruction_key_to_ind Dont`t Has: ",instruction_key)
			return export_file_system
		var ind = link_instruction_key_to_ind[instruction_key]
		
		link_to_ind[instruction_key] = ind
	
	metadata_all_link_file.data = link_to_ind
	
	export_file_system.AddObjInArray(
		ExportConst.ExportMetadataDir,
		metadata_all_link_file,
		ExportConst.AllLinkFileId
		)
	
	var metadata_ready_link_file := LeFile.new()
	
	var ready_link_to_ind : Dictionary
	for link in ready_link: 
		var instruction_key = export_func.FromExportLinkToToInstructionKey(link)
		
		if ! link_instruction_key_to_ind.has(instruction_key):
			push_error("link_instruction_key_to_ind Dont`t Has: ",instruction_key)
			return export_file_system
		var ind = link_instruction_key_to_ind[instruction_key]
		
		ready_link_to_ind[instruction_key] = ind
	
	metadata_ready_link_file.data = ready_link_to_ind
	export_file_system.AddObjInArray(
		ExportConst.ExportMetadataDir,
		metadata_ready_link_file,
		ExportConst.ReadyLinkFileId
		)
		
	var metadata_all_system_file := LeFile.new()
	
	var all_system : Array[String]
	if import_path_ar:
		all_system.append(ImportConst.ImportDir)
	
	for link in occupied_link:
		if all_system.has(link.data_key):
			continue
		all_system.append(link.data_key)
	
	metadata_all_system_file.data = all_system
	export_file_system.AddObjInArray(
		ExportConst.ExportMetadataDir,
		metadata_all_system_file,
		ExportConst.AllSystemFileId
		)
	
	return export_file_system

func IsExportLinkUnic( link_ar : Array[ExportLink], unic_link : ExportLink ) -> bool:
	for link in link_ar:
		if link.data_key == unic_link.data_key:
			if link.id_obj == unic_link.id_obj:
				if link.link_name == unic_link.link_name:
					return false
	return true

func IsLePathToFileUnic( 
	le_path_to_file_ar : Array[LePathFile], unic_le_path_to_file 
	) -> bool:
	for le_path_to_file in le_path_to_file_ar:
		if le_path_to_file.data_key == unic_le_path_to_file.data_key:
			if le_path_to_file.file_id == unic_le_path_to_file.file_id:
				if le_path_to_file.data == unic_le_path_to_file.data:
					return false
	return true

func BakeFullLink( 
		start_graph_data : GraphNodeData, full_link : Dictionary, 
		baker_rule : BakerRule, link_instruction_key_to_ind : Dictionary
		) -> BakeDataContainer:
	
	var data_container := DataContainer.new()
	var new_link_ar : Array[ExportLink]
	var new_import_path_ar : Array[LePathFile]
	
	var graph_data_to_step := GetGraphDataToStep(full_link, baker_rule, link_instruction_key_to_ind)
	
	var free_graph_node_data : Array[GraphNodeData]
	free_graph_node_data.append(start_graph_data)
	
	var occupied_graph_node_data : Array[GraphNodeData]
	
	while ! free_graph_node_data.is_empty():
		
		var curent_graph_node_data = free_graph_node_data.pop_back()
		occupied_graph_node_data.append(curent_graph_node_data)
		
		var curent_step_data = GetCurentStep( graph_data_to_step, curent_graph_node_data )
		if ! curent_step_data:
			push_warning("curent_step_data Is Null")
			continue
		
		data_container.step_ar.append(curent_step_data)
		
		if curent_step_data.step_type == DataStepConst.Step_Type.Link:
			new_link_ar.append(
				ExportFunc.new().FromInstructionKeyToMetadata(curent_graph_node_data.instruction_key)
				)
		elif curent_step_data.step_type == DataStepConst.Step_Type.LinkImport:
			if ! curent_step_data.step_data is LePathFile:
				push_error("LinkImport.step_data Is Not LePathFile")
			else:
				new_import_path_ar.append(
					curent_step_data.step_data
					)
		
		var curent_line_group = full_link[curent_graph_node_data]
		
		if curent_line_group is LineGroup:
			for ind in curent_line_group.link_forward.size():
				
				if ind == curent_step_data.max_conection:
					print(DataStepConst.Step_Type.keys()[curent_step_data.step_type],  " Max Connection")
					break
				
				var curent_link = curent_line_group.link_forward[ind]
				if curent_link is FullLine:
					var to_step_data = GetCurentStep(graph_data_to_step, curent_link.to_data)
					if ! to_step_data:
						push_warning("to_step_data Is Null")
						continue
					
					curent_step_data.next_step_dict[curent_link.from_key] = to_step_data
					
					if ! occupied_graph_node_data.has( curent_link.to_data ):
						if ! free_graph_node_data.has( curent_link.to_data ):
							free_graph_node_data.append( curent_link.to_data )
				
		else:
			push_warning("full_link[curent_graph_node_data]) Is Not LineGroup") 
	
	var bake_data_container := BakeDataContainer.new()
	
	data_container.data_name = start_graph_data.GetData(EditorConst.DataKey.FirstData)
	
	bake_data_container.data_container = data_container
	bake_data_container.new_link_ar = new_link_ar
	bake_data_container.new_import_path_ar = new_import_path_ar
	
	return bake_data_container

func GetCurentStep( graph_data_to_step : Dictionary, curent_graph_node_data : GraphNodeData) -> DataStep:
	var curent_step_data
	if ! graph_data_to_step.has(curent_graph_node_data):
		push_warning("graph_data_to_step ERROR (Сheck BakeRule)")
		return
	curent_step_data = graph_data_to_step[curent_graph_node_data]
	if ! curent_step_data is DataStep:
		push_warning("curent_step_data Is Not DataStep")
		return
	return curent_step_data 

func GetGraphDataToStep(
	full_link : Dictionary, baker_rule : BakerRule, link_instruction_key_to_ind : Dictionary
	) -> Dictionary:
	var graph_node_data_to_step : Dictionary
	
	if ! ui_node_manager:
		push_error("GetScenePreworkData ERROR")
		return graph_node_data_to_step
	
	for graph_node_data in full_link:
		if ! graph_node_data is GraphNodeData:
			push_warning("graph_node_data Is Not GraphNodeData")
			return graph_node_data_to_step
		
		var graph_node_main_instr = ui_node_manager.FromInstructionKeyToGraphNodeMainInstr(
			graph_node_data.instruction_key
			)
		
		var make_step_rule := GetMakeStepRuleFromType( 
			baker_rule,
			graph_node_main_instr.type
			)
		
		var new_step := DataStep.new()
		
		if graph_node_main_instr.type == EditorConst.GraphNodeType.MakeStepLink:
			new_step.step_type = DataStepConst.Step_Type.Link
			
			if ! link_instruction_key_to_ind.has(graph_node_data.instruction_key):
				push_error("link_instruction_key_to_ind Not Has ",graph_node_data.instruction_key)
				return graph_node_data_to_step
			new_step.step_data = link_instruction_key_to_ind[graph_node_data.instruction_key]
			
			new_step.max_conection = ExportConst.CustomMaxConnection
		elif graph_node_main_instr.type == EditorConst.GraphNodeType.MakeImportLink:
			new_step.step_type = DataStepConst.Step_Type.LinkImport
			
			var link := LePathFile.new()
			link.data_key = graph_node_data.instruction_key.split("/")[0]
			link.file_id = graph_node_data.instruction_key.split("/")[1]
			new_step.step_data = link
			
			new_step.max_conection = ExportConst.CustomMaxConnection
		else:
			if ! make_step_rule:
				push_error("MakeStepRule Not Find For Instr: ",graph_node_main_instr.type) 
				return graph_node_data_to_step
			
			new_step.step_type = make_step_rule.step_type
			new_step.step_data = graph_node_data.data
		
			new_step.max_conection = make_step_rule.max_next_step
		
		if graph_node_data_to_step.has(graph_node_data):
			push_warning("graph_node_data ERROR")
		
		graph_node_data_to_step[graph_node_data] = new_step
	
	return graph_node_data_to_step

func GetMakeStepRuleFromType( baker_rule : BakerRule, type : EditorConst.GraphNodeType ) -> MakeStepRule:
	## Перебор В Стандартном
	for make_step_rule_f in baker_rule.make_step_ar:
		if make_step_rule_f.graph_node_type == type:
			return make_step_rule_f
	
	## Перебор В Библиотеке
	for library_baker_rule in baker_rule_ar_libarary:
		for make_step_rule_f in library_baker_rule.make_step_ar:
			if make_step_rule_f.graph_node_type == type:
				return make_step_rule_f
	
	return 

func FromDataKeyToBakerRule( data_key : String ) -> BakerRule:
	for layer in layer_ar:
		if layer is EditorLayer:
			if layer.resource_name == data_key:
				return layer.baker_rule
	push_error("BakerRule Is Null")
	return
