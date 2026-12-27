extends LeFile
class_name LeSceneFile 

@export var scene_name : String = "New Scene"
@export var ui_scene : SceneUi

@export var graph_node_data_ar : Array[GraphNodeData]
@export var base_connection_line_ar : Array[BaseConnectionLine]
@export var full_link : Dictionary

@export var variable_space : Array[String]
@export var signal_space : Array[String]
