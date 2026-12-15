extends RefCounted
## a queue for Events.[br]
## [color=red]WARNING[/color]: [method LovelyEvent.update] is automatically called
## via [LovelyEvent] global singleton.
class_name EventQueue

enum ProcessType { PROCESS, PHYSICS_PROCESS }

## just an error message for internal use.
const ERR_QUEUEOFIDEXISTS = "EventQueue \"%s\" already exists! try a different name!"

var name: String = "" ## name/ID of [EventQueue].
var pause: bool = false ## pauses the specified [EventQueue].
var is_empty: bool = true ## shows if [member Event_queue] is empty.
var is_looping: bool = false ## if current Event within queue is being run for more than one [method _process].
var is_running: bool = false ## shows whether [Event]s are being run in this queue or not.
var is_essential: bool = false ## cannot be deleted via [method LovelyEvent.delete_queue] if true.
var Event_queue: Array[ Event ] = [] ## queue for Events.

var can_skip : bool = false ## determines whether upcoming [Event]s can be skipped or not.
var is_skipping : bool = false ## shows whether [Event]s are being skipped currently or not.

var ignore_main_queue : bool = false ## sets whether queue runs along-side the main queue or not.
var runs_while_pause_all : bool = false ## sets whether queue runs while [LovelyEvent] is paused.

## checks this [Array] of [Callable]s before updating.[br]
## see: [method EventQueue.add_update_check].
var extra_checks : Array[Callable] = []


func _init( queue_ID: String, run_while_pause_all: bool = false, run_with_main_queue: bool = false ) -> void:
	name = queue_ID
	runs_while_pause_all = run_while_pause_all
	ignore_main_queue = run_with_main_queue
	if not LovelyEvent.queue_list.has( queue_ID ):
		LovelyEvent.queue_list[queue_ID] = self
	else:
		push_error( ERR_QUEUEOFIDEXISTS % name )


## [Callable] must return [code]bool[/code].
## used before the update process to check if queue should be updated.
func add_update_check( check_func: Callable ) -> void:
	extra_checks.append( check_func )


## used internally to check if [EventQueue] can be updated or not.
func check_can_update() -> bool:
	if check_main_queue_check() and check_pause_check():
		return true
	for check in extra_checks:
		if check.call():
			return true
	is_running = false
	return false


## internal check for [method EventQueue.check_can_update].
func check_main_queue_check() -> bool:
	if ignore_main_queue or ( not ignore_main_queue and not LovelyEvent.main_queue.is_running ):
		return true
	return false


## internal check for [method EventQueue.check_can_update].
func check_pause_check() -> bool:
	if not pause:
		return true
	if (not LovelyEvent.pause_all) or (runs_while_pause_all and LovelyEvent.pause_all):
		return true
	return false


## adds [param Event] to end of queue.
func queue( event: Event ) -> void:
	Event_queue.append( event )
	event.current_queue = self
	is_empty = false


## called automatically within in process
func _update( delta: float ) -> void:
	is_empty = Event_queue.is_empty()
	# checks if empty first.
	if not Event_queue.is_empty():
		# checks if queue can update
		if not check_can_update(): return
		# if it can, updates
		is_running = true
		Event_queue[0].is_current_Event = true
		if Event_queue[0] is LoopingEvent:
			if is_skipping:
				if not can_skip: is_skipping = false
				if Event_queue[0].is_skippable:
					Event_queue[0]._on_skipped()
					_remove_top_Event()
				else:
					is_skipping = false
			else:
				var event_return_type : LoopingEvent.State = Event_queue[0]._process_event( delta, is_looping )
				_check_on_event( event_return_type )
		elif Event_queue[0] is OneShotEvent:
			Event_queue[0]._run_event()
			_remove_top_Event()
		else:
			push_error( "Event must be \"LoopingEvent\" or \"OneShotEvent\"! base \"Event\" class does nothing!" )
	else:
		is_running = false
		is_skipping = false
		can_skip = false





## checks output of looping event, reacts accordingly
func _check_on_event( event_return_type: LoopingEvent.State ) -> void:
	match event_return_type:
		LoopingEvent.State.UNFINISHED:
			is_looping = true
			is_running = false
		LoopingEvent.State.FINISHED:
			is_looping = false
			_remove_top_Event()
		LoopingEvent.State.ERROR:
			push_error( "error with Event of ID \"",Event_queue[0].EID,"\" in queue ",name )
			is_looping = false
			_remove_top_Event()
		_:
			push_error( "Events should always return an Event.State! please do this!" )
			is_looping = false
			_remove_top_Event()


## removes top Event from the [member Event_queue].
func _remove_top_Event() -> void:
	if not Event_queue.is_empty():
		Event_queue[0].is_current_Event = false
		Event_queue.remove_at( 0 )
	is_empty = Event_queue.is_empty()
	if not is_empty:
		_update( LovelyEvent.get_process_delta_time() )
	else:
		is_running = false


## removes specific Event from the [member Event_queue].
func remove_specific_Event( event: Event ) -> void:
	if Event_queue.has( event ):
		if event.is_current_event: event.is_current_event = false
		Event_queue.erase( Event )
	is_empty = Event_queue.is_empty()


## begins skipping [Event]s
func skip() -> void:
	if can_skip:
		is_skipping = true


## empties/clears the [member Event_queue].
func clear() -> void:
	for Event in Event_queue:
		Event.is_current_Event = false
	Event_queue.clear()
	is_empty = true
	is_running = false


## 
func has_event_type_queued( Event_class_type: Variant ) -> bool:
	for Event in Event_queue:
		if is_instance_of( Event, Event_class_type ):
			return true
	return false


## deletes the entire queue (the queue and object)
func delete() -> void:
	if not is_essential:
		LovelyEvent.delete_queue( self )
	else:
		push_error( LovelyEvent.err_cannotDeleteEssentialQueue )
