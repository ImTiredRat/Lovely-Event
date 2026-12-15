@abstract
class_name OneShotEvent
extends Event
## An [Event] that runs once by calling [method _run_event], then it deleted.[br][br]
## [note] Be sure to call the [method queue] function after initializing![/note]

## runs this function once
@abstract func _run_event() -> void
