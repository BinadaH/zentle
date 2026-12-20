class_name ChunkManager

var chunks : Dictionary[Vector2i, ChunkInstance] = {}

var curr_loaded: Dictionary[Vector2i, ChunkInstance] = {}

var is_opening_file = false

func reset():
	for chunk in chunks:
		chunks[chunk].clear()
	
	chunks = {}
	curr_loaded = {}

func add_chunk(chunk: ChunkInstance):
	chunks[chunk.position] = chunk

func update_node(node) -> Vector2i:
	var curr_chunk = null
	if node.has_meta("chunk"):
		curr_chunk = node.get_meta("chunk")
		
	var pos = node.position
	if node is Line2D:
		pos = node.points[0]
	var chunk_pos = Vector2i((pos / EditorData.chunk_size).floor())
	
	if curr_chunk:
		if !is_opening_file:
			chunks[curr_chunk].to_be_saved = true
		if chunk_pos == curr_chunk: return curr_chunk
		elif chunks.has(curr_chunk):
			chunks[curr_chunk].remove_node(node)
		
	if !chunks.has(chunk_pos):
		chunks[chunk_pos] = ChunkInstance.new(chunk_pos)
	chunks[chunk_pos].add_node(node)
	if !is_opening_file:
		chunks[chunk_pos].to_be_saved = true
	
	node.set_meta("chunk", chunk_pos)
	
	return chunk_pos

func remove_node(node):
	if node.has_meta("chunk"):
		var chunk = node.get_meta("chunk")
		if chunks.has(chunk):
			chunks[chunk].remove_node(node)
			chunks[chunk].to_be_saved = true
	node.remove_meta("chunk")

func update():
	var cam_pos = EditorData.camera.position
	var cam_chunk = Vector2i(cam_pos / EditorData.chunk_size)
	var new_loaded = []
	for x in range(-1, 2):
		for y in range(-1, 2):
			var curr_chunk = cam_chunk + Vector2i(x, y)
			if chunks.has(curr_chunk):
				if !curr_loaded.has(curr_chunk):
					chunks[curr_chunk].load_all()
					curr_loaded[curr_chunk] = chunks[curr_chunk]
				new_loaded.append(curr_chunk)
				
	EditorData.draw_ui.queue_redraw()
					
	for chunk in curr_loaded.keys():
		if chunk not in new_loaded:
			curr_loaded[chunk].unload_all()
			curr_loaded.erase(chunk)
