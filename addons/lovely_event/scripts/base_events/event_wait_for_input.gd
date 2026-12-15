class_name Event_waitForInput
extends LoopingEvent
## waits for user input of given

var input : String

## checks for [param action], will not continue queue until [param action] is pressed.[br][br]
## NOTE: if no [param action] is given, will check/accept any input.
func _init( action : StringName = "" ) -> void:
	input = action
	super._init()


func _process_event( delta : float, _is_looped : bool ) -> State:
	if input == "":
		if Input.is_anything_pressed():
			return State.FINISHED
	else:
		if InputMap.has_action( input ):
			if Input.is_action_just_pressed( input ):
				return State.FINISHED
		else:
			push_error( EID,": input action \"",input,"\" does not exist!" )
			return State.ERROR
	return State.UNFINISHED
