extends EventQueue
class_name TempEventQueue

var has_had_an_Event: bool = false


func update( delta: float ) -> void:
	check_delete()
	# checks if any Events have populated this queue, at all. if so, yes. you may delete yourself.
	if Event_queue.size() > 0: has_had_an_Event = true
	super._update( delta )


func check_delete() -> void:
	if has_had_an_Event and is_empty:
		# I WAS MADE FOR THIIIIIS!!
		LovelyEvent.remove_queue( self )
