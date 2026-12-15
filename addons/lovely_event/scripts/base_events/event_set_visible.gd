class_name Event_setVisible
extends OneShotEvent
## sets node visibilty on execution.

# 2D and 3D nodes have visible property, but both are extentions of different base classes,
# so just going with Node.
var n : Node
var is_visible : bool

## sets [param node]'s visilibty to [param visible] on _process_event.
func _init( node : Node, visible : bool ) -> void:
	n = node
	is_visible = visible
	super._init()


func _run_event() -> void:
	if n and n.visible != null:
		n.visible = is_visible
	else:
		push_error( "node \"",n,"\" has no property named visible. make sure it extends either CanvasItem or Node3D." )
