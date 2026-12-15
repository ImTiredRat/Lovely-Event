class_name Event_waitFrames
extends LoopingEvent
## waits X frames before continuing queue.

var frames_run : int = 0
var frame_wait : int
var can_skip : bool

## waits [param frames_to_wait] frames before continuing queue.
func _init( frames_to_wait : int = 1, skippable : bool = false ) -> void:
	frame_wait = frames_to_wait
	RenderingServer.frame_post_draw.connect( updated_frame )
	can_skip = skippable
	super._init()


func _get_is_skippable() -> bool:
	return can_skip


func _process_event( _delta : float, _is_looped : bool ) -> State:
	if frames_run >= frame_wait:
		return State.FINISHED
	return State.UNFINISHED


func updated_frame() -> void:
	if is_current_Event:
		frames_run += 1
