class_name StoryData
## Reads the story's data files. Acts 1 and 2 live in story/, and each later act keeps its
## own copy of the same files in its own folder (story/act3/places.json and so on), which
## are added on top. Then each act can be written without touching the others' files.

const LATER_ACTS := ["act3", "act4", "act5"]


## Reads a file such as "places.json", with every later act's file of that name added on.
static func load_file(file_name: String) -> Variant:
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://story/" + file_name))
	for act in LATER_ACTS:
		var path := "res://story/%s/%s" % [act, file_name]
		if not FileAccess.file_exists(path):
			continue
		var more = JSON.parse_string(FileAccess.get_file_as_string(path))
		if data is Array:
			data.append_array(more)
		else:
			data.merge(more, true)
	return data
