class_name Event_canSkip
extends OneShotEvent
## sets whether upcoming Events can be skipped or not

var skip : bool

func _init( can_skip : bool ) -> void:
	skip = can_skip
	super._init()


func _run_event() -> void:
	current_queue.can_skip = skip
	if not skip and current_queue.is_skipping:
		current_queue.is_skipping = false
