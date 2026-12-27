class_name ScreenplayEditor
extends Control
## A full-screen page to write a screenplay in. In a browser it is a text
## box of the page itself, laid over the game, because a phone's own
## keyboard (Vietnamese typing, paste, autocorrect) does not reach a Godot
## text box well; its button is on top, where the keyboard does not cover
## it. Elsewhere it is a TextEdit.
## [codeblock]
## var editor := ScreenplayEditor.new()
## editor.text = source
## editor.closed.connect(func(text: String) -> void: ...)
## [/codeblock]

signal closed(text: String)

const POLL_SEC: float = 0.2
## Builds the page's text box; `falemagScript` holds the text once done.
const OPEN_JS: String = """(function(text, done, heading, copy) {
	window.falemagScript = null;
	var page = document.createElement('div');
	page.style.cssText = 'position:fixed;inset:0;z-index:1000;display:flex;flex-direction:column;background:#1b2035;padding:max(10px,env(safe-area-inset-top)) 10px max(10px,env(safe-area-inset-bottom))';
	var box = document.createElement('textarea');
	box.value = text;
	box.spellcheck = false;
	box.style.cssText = 'flex:1;width:100%;box-sizing:border-box;font:16px/1.6 system-ui,sans-serif;color:#f3e6c8;background:#262d4a;border:0;border-radius:10px;padding:12px;resize:none;outline:none';
	var button = document.createElement('button');
	button.textContent = done;
	button.style.cssText = 'margin-bottom:10px;height:48px;flex:none;font:600 18px system-ui,sans-serif;color:#f3e6c8;background:#d2462e;border:0;border-radius:10px';
	button.onclick = function() { window.falemagScript = box.value; page.remove(); };
	page.appendChild(button);
	if (heading) {
		var label = document.createElement('div');
		label.textContent = heading;
		label.style.cssText = 'color:#b9ad93;font:16px/1.4 system-ui,sans-serif;margin:0 4px 10px;flex:none';
		page.appendChild(label);
	} else {
		var copyButton = document.createElement('button');
		copyButton.textContent = copy;
		copyButton.style.cssText = 'margin-bottom:10px;height:44px;flex:none;font:600 16px system-ui,sans-serif;color:#f3e6c8;background:#262d4a;border:0;border-radius:10px';
		copyButton.onclick = function() { box.focus(); box.select(); if (navigator.clipboard) { navigator.clipboard.writeText(box.value); } else { document.execCommand('copy'); } };
		page.appendChild(copyButton);
	}
	page.appendChild(box);
	['keydown', 'keyup', 'keypress'].forEach(function(kind) { page.addEventListener(kind, function(e) { e.stopPropagation(); }); });
	document.body.appendChild(page);
})"""

var text: String = ""
## What is being written, above the box; "" for a whole script, which can
## then be copied with one button.
var heading: String = ""

var _box: TextEdit
var _poll_left: float = POLL_SEC


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(OS.has_feature("web"))
	if OS.has_feature("web"):
		JavaScriptBridge.eval("%s(%s, %s, %s, %s)" % [OPEN_JS, JSON.stringify(text), JSON.stringify(tr("STUDIO_DONE")), JSON.stringify(heading), JSON.stringify(tr("STUDIO_COPY_TEXT"))])
		return
	var backdrop := ColorRect.new()
	backdrop.color = Palette.BACKDROP
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var rows := VBoxContainer.new()
	rows.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
	rows.add_theme_constant_override(&"separation", 12)
	add_child(rows)
	if heading != "":
		rows.add_child(StudioKit.make_label(heading, &"DimLabel", true))
	else:
		rows.add_child(StudioKit.make_button("STUDIO_COPY_TEXT", func() -> void: DisplayServer.clipboard_set(_box.text)))
	_box = TextEdit.new()
	_box.text = text
	_box.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows.add_child(_box)
	var done := PressButton.new()
	done.text = "STUDIO_DONE"
	done.theme_type_variation = &"PrimaryButton"
	done.custom_minimum_size.y = 88
	done.pressed.connect(func() -> void: _close(_box.text))
	rows.add_child(done)
	_box.grab_focus()


func _process(delta: float) -> void:
	_poll_left -= delta
	if _poll_left > 0.0:
		return
	_poll_left = POLL_SEC
	var written: Variant = JavaScriptBridge.eval("window.falemagScript")
	if written is String:
		_close(written)


func _close(written: String) -> void:
	set_process(false)
	closed.emit(written)
	queue_free()
