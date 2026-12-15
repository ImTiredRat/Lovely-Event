@abstract
class_name Event
extends RefCounted
## [important] If you want to create and [method queue] an [Event], use [OneShotEvent] or [LoopingEvent]![/important][br][br]

## Event ID, generated automatically via class name
var EID : String
var current_queue : EventQueue
var is_current_Event : bool = false


func _init() -> void:
	# gets name of the current Event script
	EID = get_script().get_global_name()


## queues self into given [param Event_queue].[br]
## if no [param Event_queue] is given, sends it to default queue ([member LovelyEvent.main_queue] by default).
func queue( Event_queue : EventQueue = null ) -> void:
	LovelyEvent.queue( self, Event_queue )
	current_queue = Event_queue
