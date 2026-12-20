class_name ChunkInstance

var to_be_saved = false
var nodes = []
var position : Vector2i

func _init(pos: Vector2i):
	position = pos

func load_all():
	EditorFuncs.canvas_manager.add_objs(nodes)

func unload_all():
	EditorFuncs.canvas_manager.remove_objs(nodes)

func add_node(node):
	nodes.append(node)

func remove_node(node):
	nodes.erase(node)

func clear():
	for node in nodes:
		if is_instance_valid(node):
			node.queue_free()
