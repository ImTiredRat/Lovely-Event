@abstract
class_name LoopingEvent
extends Event
## An [Event] which loops [method _process_event] until it returns [enum State.FINISHED] or [enum State.ERROR][br][br]
## [note] Be sure to call the [method queue] function after initializing![/note]

## return type for [method _process_event] function.
enum State { FINISHED, UNFINISHED, ERROR }

## by default, [Event]s are skippable as long as [method _get_is_skippable] returns true.
var is_skippable: bool:
	get(): return _get_is_skippable()


## replace this if you want a non-skippable event!
func _get_is_skippable() -> bool:
	return true

## 
@abstract func _process_event( delta: float, is_looped: bool ) -> State;

## called when event is skipped
func _on_skipped() -> void:
	pass
