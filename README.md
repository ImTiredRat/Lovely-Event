<div align="center"><img src="/icon.png" /></div>

# Lovely Event

A light-weight but flexible **event sequencer** add-on for Godot based off my original Love2D event sequencer system, hence the name!

## Backstory

I've been using different itterations of this addon at the center of my projects since I started gamedev around 2017. it started as a
Love2D script that I ported over to Godot and evolved over time into what it is now. My goal with this project is to help others with
this addon. I hope this addon serves others like it has for me for so many years.\
(if you want to see my terrible original Love2D version, you can see it [here](https://github.com/Schwegg/Love2D-Lovely-Event/tree/main)!)

## How to Install

1. Download the repository and move 'addons/lovely_event' folder into your Godot project.
2. Go to 'Project Settings -> Plugins' and check enable on the plugin.

## Basic Rundown

What is an "event system"? Well for this project it refers to a setup of three components:
1. `LovelyEvent` - the singleton global manager which updates and manages queues.
2. `EventQueue` - a queue which holds events and manages the events within itself.
3. `Event` - the individual events which populate the queues.

These three components work together to create this addon.\
`Event`s are executed in order. `OneShotEvent`s will execute once while `LoopingEvent`s will execute every `_process()` call if they aren't finished on first execution.\
Once a `LoopingEvent` returns that it's finished, it removes that event from the queue and executes the next event in the queue.

This is helpful for executing things in sequence, but not immediately.\
In my time I've used it for everything from managing level loading, scene transitions, dialogue and executing cutscenes.

The main thing that makes this so useful is that it acts similar to a coroutine, if running a `LoopingEvent` the queue waits for a response from the currently executing event. Until it recieves either a\
`LoopingEvent.State.FINISHED` or `LoopingEvent.State.ERROR`, it will execute that event every `_process()`. `OneShotEvent`s on the other hand execute once and are finished right away.

## Examples

Here's an example from one of my projects, because of how I title these it probably doesn't take much to figure out what each `Event`s functionality is.

```gdscript
func set_level( level_id: String, target_door: String = "" ) -> void:
	if current_level != null:
		# fade to black transition, waits for transition to finish.
		Event_fadeOn.new().queue()
	else:
		# starts at black screen
		fade_blank()
	Event_setMenu.new( Global.Menus.LOADING ).queue()
	Event_loadLevel.new( level_id, target_door ).queue()
	Event_wait.new( 0.5 ).queue()
	Event_setMenu.new( Global.Menus.NONE ).queue()
```

That example comes from my level loading manager, specifically a function which you call to change levels.\
Rather than having `yield` or `await` I can simply call a function that queues in a few events and voila,\
I have myself a sequence of events that transitions to a new level!

Or, how about this:

```gdscript
func on_enter() -> void:
	Event_actorSetDisabled.new( Global.node_player, true ).queue()
	# fade from black transition, waits for transition to finish.
	Event_fadeToScene.new( LevelManager.Transitions.DEFAULT ).queue()
	Event_queueDialogue.new( "test" ).queue()
```

A simple set of events which triggers on entering a level. You can probably figure out what the events entail by their names.\
All to say, I've included and iterrated on these scripts turned addon over the years and they've helped me make various projects, and I hope it will help you as well.

## The First Step

After [installation](#how-to-install), you're pretty much set up and ready to get going.\
By default, `LovelyEvent` has a single event queue called the `LovelyEvent.main_queue` event queue. this queue is what events are sent to by default.

To start out, you call an event via their Class name, eg.

```gdscript
Event_print.new( "example text!" ).queue()
```

This queues an event into the event queue. but there's more than one way to queue an event.\
You can queue an event from `Event`, `EventQueue` or even from directly `LovelyEvent` eg.

```gdscript
# queueing an Event
Event_example.new().queue()

# queueing an Event from an EventQueue
example_queue.queue( Event_example.new() )

# queueing an Event from LovelyEvent
LovelyEvent.queue( Event_example.new() )
```

If no queue is specified when calling `.queue()` from `LovelyEvent` or `Event` sends the event into the default queue, which is `LovelyEvent.main_queue`.\
To specify which queue to send the event to, it's as simple as:

```gdscript
# queues into the EventQueue "example_queue"
Event_example.new().queue( example_queue )

# or from LovelyEvent:
LovelyEvent.queue( Event_example.new(), example_queue )
```

## Using LovelyEvent (The Global Singleton)

If you want to replace the default queue `Event`s are put into, you can do so by replacing `LovelyQueue.default_queue_check` like this:

```gdscript
func example_queue_check_replacer( new_event : Event ) -> bool:
	if in_dialogue:
		dialogue_queue.queue( new_event )
		return true # has queued event, will NOT queue event in default queue
	# has failed check, sends event to LovelyEvent.main_queue
	return false

LovelyEvent.default_queue_check = example_queue_check_replacer
```

> [!NOTE]
> Any function replacing `LovelyEvent.default_queue_check` **MUST** return a bool.\
> returning `true` means the event was queued into a different queue.\
> returning `false` means the event was not queued and will be queued into `LovelyEvent.main_queue`. 

This replaces the default check function and allows you to interject and have events by default queue into a different `EventQueue`.

Can't find that `EventQueue` you created? have no fear! you can call this to get an `EventQueue` by its `ID`:

```gdscript
var that_one_queue : EventQueue = LovelyEvent.get_queue_by_ID( "exampleID" )
```

What about pausing all `EventQueues` at once? simple, set `LovelyEvent.pause_all` to true!

Need to manually delete a queue? `LovelyEvent.delete_queue()` will get that job done for you.

## Creating and Using a Queue

`EventQueue`s are helpful if you need more than just the main queue. Whenever I create projects, I have two queues. first is the main queue, then is the
Dialogue queue, which runs while the player is in dialogue. Separating the queues into two allows me to pause one queue while dialogue is running and still
be able to execute functions without having to clear or distrupt the main queue. Because of this, I added the functionality of having more than one queue.

Let's start with creating an `EventQueue`. There's Three main types.
1. `EventQueue` - basic event queue, runs events in sequence.
2. `LinkedEventQueue` - this queue works the same as the base `EventQueue`, but is "linked" to a node. Once that node no longer exists, it clears and deletes itself from `LovelyEvent.queue_list`.
3. `TempEventQueue` - this is made specifically for when you need a one-off queue to run a set of events that'll delete itself after finishing all events within itself.

Now, let's create a queue!

```gdscript
var queue_example := EventQueue.new( "exampleID" )
```

And there you have it. simply feed it an `ID` and that's that.
There's also two optional parameters, like `run_while_pause_all` which allows the queue to keep running while `LovelyEvent.pause_all` is true.\
Or, if it shouldn't pause its queue while `LovelyEvent.main_queue` is running? set `run_with_main_queue` to true.\

Additional variables you can set per `EventQueue` include:
- `EventQueue.pause` pauses the individual `EventQueue`.
- `EventQueue.is_essential` which disables deletion of the queue from `LovelyEvent.delete_queue`/`LovelyEvent.delete_queue_by_ID` and `EventQueue.delete`.
- `ignore_main_queue` can be set at init, or individually for the same effect.
- `runs_while_pause_all` can be set at init, or individually for the same effect.

> [!NOTE]
> when creating a new `EventQueue`, it must have a unique ID! otherwise it *will* overwrite any `EventQueue` of the same name!

What if you want to check if something else is running or should stop an event from running? try `EventQueue.add_update_check` out:

```gdscript
func example_check() -> bool:
	if example_thing == true:
		return false
	return true

example_queue.add_update_check( example_check )
```

> [!NOTE]
> all checks added must return a `bool`\
> returning `true` if the `EventQueue` can update.
> returning `false` if the `EventQueue` shoulnd't update.

Now, before every update, it will run any given function(s) to determine if it should update or not.

Need to remove the current, or a specific event within the `EventQueue`'s queue? `EventQueue.remove_top_event()` and `EventQueue.remove_specific_event()` has you covered.\
Need the entire queue to be cleared? `EventQueue.clear()` exists for that exact reason!

And, finally. If you want to check if an `EventQueue` is currently running or empty..? you guessed it. `EventQueue.is_running` and `EventQueue.is_empty` are, in fact, a thing.

## Events! Events! Events!

The heart of the operation, the thing that makes this all fit together... `Event`s.

the default `Event` class does nothing on its own, however I've bundled in some general-use example `Event`s with the addon! These are perfect for learning the basic structure of an event.
Let's take a peek inside `Event_wait`!

```gdscript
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
```

This is a simple looping event that perfectly shows the basic structure of an `Event` extending class!\
the `_init()` function sets any input parameters **AND** calls `super._init()`.\
the `_process_event()` function has an input of
 - `delta` (deltatime)
 - `_is_looped` (whether the event is running more than once.)
You might also notice the function returns `State`! this is essential for any event that it returns the outcome!\
Is it `State.FINISHED`? or maybe it needs more time to run, in that case it'd be `State.UNFINISHED`.\
ran into an error? that's what `State.ERROR` is for! keeping events from never ending when encountering an error.

And that's about it! it's quite a simple plugion/addon, but what it lacks in substance it makes up for in what it can achieve.

Let's look at another type of `Event`, eg. `OneShotEvent`s!

```gdscript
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
```

While this has a similar structure to `LoopingEvent`, the notable difference is this one runs [i]once[/i].\
The `_init` function is identicle to that of `LoopingEvent`, as that's based on the `Event` class.\
The big difference, however is rather than using `_process_event()` it uses `_run_event()` which returns void, no need to return anything here since it's only run a single time!

## (NEW!) Event Skipping!

Event skipping is a feature added with v1.1! but what is it and how does it work?

Event skipping is a system which allows you to skip *skippable* events. But what classifies an event as skippable?\
For an event to be skippable, it must be a `LoopingEvent` and must have `is_skippable` set to true.\
As of v2.0 You can set `is_skippable` by replacing the `_get_is_skippable` function and returning true/false.

Now that you have that set up, you can work on the next part.. actually skipping events. To do this you need to first enable the ability to skip within the queue. To do this you can queue `Event_canSkip`, eg.

```gdscript
Event_canSkip.new( true ).queue()
```

next, simply call the `EventQueue` method `EventQueue.skip()` In a game, for example, you can do something like this:

```gdscript
if Input.is_action_just_pressed( "ui_up" ):
	example_queue.skip();
```

And voila! Any skippable events that come after calling `EventQueue.skip()` will be skipped over.

Okay, now how do you stop skipping.. Easy! skipping will be disabled on reaching an unskippable event *or* on reaching another `Event_canSkip` event which disables skipping (has false instead of true on init).\

> [!NOTE]
> Skipping is also automatically disabled after a queue is emptied/finished. 

## Special Thanks

I'd like to thank my friends in some private dev servers for helping me not just with this iteration, but various past iterations of the same idea that eventually brought the project
here. Without their help I wouldn't have been able to make this.

Extremely special thanks to my friend [TreeMitri](https://github.com/TreeMitri) who helped me develop the most recent iteration and is literally the reason why `Event`s are no longer just a single function,
but an entire class with its own ernum return type.

Another special thanks to my friend [Fish](https://github.com/felinusfish) who bullied me into reworking parts of the system, you can thank them for v2.0! + for me editing the code to be more "readable".

Thanks to anyone who actually read all this! I wish you the best of luck and hope these scripts help your future endeavors!
