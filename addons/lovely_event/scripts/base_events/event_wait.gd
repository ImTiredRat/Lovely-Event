class_name Event_wait
extends LoopingEvent
## waits X seconds before continuing queue.

var wait_time: float
var can_skip: bool

## waits [time] seconds before continuing queue.
func _init( time: float = 1.0, skippable: bool = false ) -> void:
	wait_time = time
	can_skip = skippable
	super._init()


func _get_is_skippable() -> bool:
	return can_skip


func _process_event( delta: float, _is_looped: bool ) -> State:
	wait_time = max( wait_time-delta, 0 )
	return State.FINISHED if wait_time == 0 else State.UNFINISHED
