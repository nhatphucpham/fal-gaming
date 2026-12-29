class_name TextFiles
extends RefCounted
## Takes text files into the studio and hands files out: through the
## browser on the web, through the system's file window elsewhere.
## [codeblock]
## TextFiles.open(self, func(text: String) -> void: read(text))
## TextFiles.save(self, "phim.json", bytes)
## [/codeblock]

const PATTERNS: PackedStringArray = ["*.json,*.txt;Kịch bản"]
## A page over the app with the browser's own file button: phones open a
## file only for a tap on the page itself, not for one the app passes on.
const OPEN_JS: String = """(function(title, pick, back) {
	var page = document.createElement('div');
	page.style.cssText = 'position:fixed;inset:0;z-index:1000;display:flex;flex-direction:column;justify-content:center;gap:12px;background:#e8eff0;padding:24px;font:600 18px system-ui,sans-serif;color:#16252a;text-align:center';
	var heading = document.createElement('div');
	heading.textContent = title;
	var input = document.createElement('input');
	input.type = 'file';
	input.accept = '.json,.txt,application/json,text/plain';
	input.style.display = 'none';
	var button = document.createElement('label');
	button.textContent = pick;
	button.style.cssText = 'padding:16px;color:#2b2107;background:#ffc857;border-radius:10px;cursor:pointer';
	button.appendChild(input);
	var cancel = document.createElement('button');
	cancel.textContent = back;
	cancel.style.cssText = 'padding:14px;font:inherit;color:inherit;background:#d0dfe2;border:0;border-radius:10px';
	cancel.onclick = function() { page.remove(); };
	input.onchange = function() {
		var file = input.files[0];
		if (!file) { return; }
		file.text().then(function(text) { page.remove(); window.falemagTakeFile(text); });
	};
	page.appendChild(heading);
	page.appendChild(button);
	page.appendChild(cancel);
	document.body.appendChild(page);
})"""

# The browser keeps no hold on it, so it must be kept here.
static var _web_taker: JavaScriptObject


## Asks for a file and calls `take` with its text; not at all when given up.
## The browser's button takes scripts only.
static func open(parent: Node, take: Callable, patterns: PackedStringArray = PATTERNS) -> void:
	if OS.has_feature("web"):
		_web_taker = JavaScriptBridge.create_callback(func(arguments: Array) -> void:
			if take.is_valid():
				take.call(str(arguments[0])))
		JavaScriptBridge.get_interface("window").falemagTakeFile = _web_taker
		JavaScriptBridge.eval("%s(%s, %s, %s)" % [OPEN_JS, JSON.stringify(parent.tr("STUDIO_IMPORT")), JSON.stringify(parent.tr("STUDIO_IMPORT_FILE")), JSON.stringify(parent.tr("STUDIO_BACK"))])
		return
	_show_dialog(parent, FileDialog.FILE_MODE_OPEN_FILE, "", patterns, func(path: String) -> void: take.call(FileAccess.get_file_as_string(path)))


## Asks for any number of files and calls `take` with their paths, for what is
## no text. Not in the browser.
static func open_paths(parent: Node, take: Callable, patterns: PackedStringArray) -> void:
	_show_dialog(parent, FileDialog.FILE_MODE_OPEN_FILES, "", patterns, take)


## Hands `bytes` over as a file; `done` is called with true once it is
## written, with false when the disk refuses.
static func save(parent: Node, file_name: String, bytes: PackedByteArray, done: Callable) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(bytes, file_name)
		done.call(true)
		return
	_show_dialog(parent, FileDialog.FILE_MODE_SAVE_FILE, file_name, ["*." + file_name.get_extension()], func(path: String) -> void: done.call(_write(path, bytes)))


static func _write(path: String, bytes: PackedByteArray) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("Studio: cannot write %s: %s" % [path, error_string(FileAccess.get_open_error())])
		return false
	return file.store_buffer(bytes)


static func _show_dialog(parent: Node, mode: FileDialog.FileMode, file_name: String, patterns: PackedStringArray, take: Callable) -> void:
	var dialog := FileDialog.new()
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.use_native_dialog = true
	dialog.file_mode = mode
	dialog.filters = patterns
	dialog.current_file = file_name
	dialog.file_selected.connect(func(path: String) -> void:
		take.call(path)
		dialog.queue_free())
	dialog.files_selected.connect(func(paths: PackedStringArray) -> void:
		take.call(paths)
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	parent.add_child(dialog)
	dialog.popup_centered_ratio(0.9)
