class_name Event_print
extends OneShotEvent
## prints out text to the console on execution.

var print_text : String

## prints out [param args] as a string to the console on _process_event.
func _init( ...args ) -> void:
	for v in args:
		print_text += str(v)
	super._init()


func _run_event() -> void:
	print( print_text )
