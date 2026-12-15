class_name Event_call
extends OneShotEvent
## Calls given function with optional given variables.

var call_function : Callable
var call_vars : Array = []

## calls [param function] with given [param variables] on _process_event.
func _init( function : Callable, ...variables ) -> void:
	call_function = function
	for v in variables:
		call_vars.append( v )
	super._init()


func _run_event() -> void:
	if not call_vars.is_empty():
		call_function.callv( call_vars )
	else:
		call_function.call()
