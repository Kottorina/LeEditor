extends EditorSystem
class_name Console 

@export_group("Ui")
@export var console_cont : Container

const TimerDeadTime : int = 2

func NewMessage( str_data : String ) -> void:
	
	if ! console_cont:
		push_error("NewMessage ERROR")
		return
	
	var label = Label.new()
	console_cont.add_child(label)
	
	label.text = str_data
	
	var timer = Timer.new()
	label.add_child(timer)
	timer.timeout.connect(label.queue_free)
	timer.start(TimerDeadTime)
