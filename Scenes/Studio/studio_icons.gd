class_name StudioIcons
extends RefCounted
## The studio's icons: line drawings on a 24 by 24 grid, kept as SVG paths
## and made into textures that stay sharp at any screen density. They are
## white and take the button's icon colour.
## [codeblock]
## button.icon = StudioIcons.get_icon(&"play")
## [/codeblock]

const SIZE: float = 30.0
## Drawn as a line; a path after "|" is filled.
const PATHS: Dictionary[StringName, String] = {
	&"play": "|M7.5 4.2v15.6a1 1 0 0 0 1.5.9l12.2-7.8a1 1 0 0 0 0-1.7L9 3.4a1 1 0 0 0-1.5.8z",
	&"pause": "|M6.5 4h3.5a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1H6.5a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1zM14 4h3.5a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1H14a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1z",
	&"previous": "M5.5 5v14|M19 5.5v13L9 12z",
	&"next": "M18.5 5v14|M5 5.5v13L15 12z",
	&"replay": "M4 4v5h5M4.6 9a8.5 8.5 0 1 1-1 5",
	&"films": "M4 5h16v14H4zM8.5 5v14M15.5 5v14M4 9.7h4.5M4 14.3h4.5M15.5 9.7H20M15.5 14.3H20",
	&"script": "M14 3H6v18h12V7zM14 3v4h4M9 12h6M9 16h6",
	&"template": "M4 10.5h16V20H4zM4 10.5L3.2 7l15.6-3.7.8 3.4zM8 6l2.5 3M13 4.8l2.5 3",
	&"import": "M12 3.5V15M7.5 10.5L12 15l4.5-4.5M4 16v4h16v-4",
	&"agent": "M5 8.5h14V19H5zM12 8.5V4.5M2.5 12.5v3M21.5 12.5v3M9 13v1.5M15 13v1.5",
	&"film": "M12 3.5a8.5 8.5 0 1 0 0 17a8.5 8.5 0 1 0 0-17z|M12 8a4 4 0 1 0 0 8a4 4 0 1 0 0-8z",
	&"settings": "M10.4 5.6L10.6 3.1L13.4 3.1L13.6 5.6L15.4 6.3L17.3 4.7L19.3 6.7L17.7 8.6L18.4 10.4L20.9 10.6L20.9 13.4L18.4 13.6L17.7 15.4L19.3 17.3L17.3 19.3L15.4 17.7L13.6 18.4L13.4 20.9L10.6 20.9L10.4 18.4L8.6 17.7L6.7 19.3L4.7 17.3L6.3 15.4L5.6 13.6L3.1 13.4L3.1 10.6L5.6 10.4L6.3 8.6L4.7 6.7L6.7 4.7L8.6 6.3zM12 9.2a2.8 2.8 0 1 0 0 5.6a2.8 2.8 0 1 0 0-5.6z",
	&"sound": "M4 9.5h3.5l5-4.5v14l-5-4.5H4zM16 9.2a4 4 0 0 1 0 5.6M18.6 6.5a7.8 7.8 0 0 1 0 11",
	&"muted": "M4 9.5h3.5l5-4.5v14l-5-4.5H4zM16.5 9.5l5 5M21.5 9.5l-5 5",
	&"expand": "M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5",
	&"shrink": "M9 4v5H4M20 9h-5V4M15 20v-5h5M4 15h5v5",
	&"undo": "M8.5 5L4 9.5L8.5 14M4 9.5h10.5a5 5 0 0 1 0 10H9",
	&"text": "M5 6V4.5h14V6M12 4.5v15M9 19.5h6",
	&"add": "M12 5v14M5 12h14",
	&"add_scene": "M20 11V6H3v13h9M7.5 6v13M17.5 14v7M14 17.5h7",
	&"add_person": "M10 4a3.8 3.8 0 1 0 0 7.6a3.8 3.8 0 1 0 0-7.6zM3 20.5a7 6 0 0 1 11-4.7M18.5 14v7M15 17.5h7",
	&"tall": "M7 3h10v18H7zM10.5 17.8h3",
	&"wide": "M2.5 6.5h19v11h-19zM18.3 10.5v3",
	&"square": "M4.5 4.5h15v15h-15z",
	&"back": "M14.5 5l-7 7 7 7",
	&"more": "M9.5 5l7 7-7 7",
	&"up": "M5 15l7-7 7 7",
	&"down": "M5 9l7 7 7-7",
	&"check": "M4.5 12.5l5 5 10-11",
	&"copy": "M9 9h11v11H9zM5 15H4V4h11v1",
	&"remove": "M4 6.5h16M9 6.5V4h6v2.5M6 6.5L7 20h10l1-13.5M10 10.5v5.5M14 10.5v5.5",
	&"place": "M3 19l6-10 4 6 2.5-3.5L21 19zM16.5 4.5a1.8 1.8 0 1 0 0 3.6a1.8 1.8 0 1 0 0-3.6z",
	&"prop": "M12 3l8 4.5v9L12 21l-8-4.5v-9zM4 7.5l8 4.5 8-4.5M12 12v9",
	&"edit": "M4 20l1-4.5L16.5 4a1.8 1.8 0 0 1 2.6 0l.9.9a1.8 1.8 0 0 1 0 2.6L8.5 19zM14.5 6l3.5 3.5",
	&"tour": "M4 6h9M4 12h9M4 18h6M17 5v13M13.5 14.5L17 18l3.5-3.5",
	&"zoom_in": "M10.5 4a6.5 6.5 0 1 0 0 13a6.5 6.5 0 1 0 0-13zM15.3 15.3L20.5 20.5M7.8 10.5h5.4M10.5 7.8v5.4",
	&"zoom_out": "M10.5 4a6.5 6.5 0 1 0 0 13a6.5 6.5 0 1 0 0-13zM15.3 15.3L20.5 20.5M7.8 10.5h5.4",
	&"person": "M12 4a3.8 3.8 0 1 0 0 7.6a3.8 3.8 0 1 0 0-7.6zM4.5 20.5a7.5 6 0 0 1 15 0",
	&"home": "M4 11l8-7 8 7M6 9.5V20h12V9.5",
	&"redo": "M15.5 5L20 9.5L15.5 14M20 9.5H9.5a5 5 0 0 0 0 10H15",
	&"effect": "M13 3L5.5 13.5H12L11 21l7.5-10.5H12z",
	&"talk": "M4 5h16v11H11l-4.5 4V16H4z",
	&"turn": "M12 3v18M9 7.5L3.5 17H9zM15 7.5l5.5 9.5H15z",
	&"turn_round": "M12 3a2.6 2.6 0 1 0 0 5.2a2.6 2.6 0 1 0 0-5.2zM12 8.2v6M7 12.6C4.6 13.4 3 14.6 3 16c0 2.5 4 4.3 9 4.3s9-1.8 9-4.3c0-1.4-1.6-2.6-4-3.4M9.3 17.6l2.9 2.7-2.9 2.7",
	&"split": "M12 4v16M4 7h5v10H4M20 7h-5v10h5",
	&"find": "M10.5 4a6.5 6.5 0 1 0 0 13a6.5 6.5 0 1 0 0-13zM15.5 15.5L20.5 20.5",
	&"tune": "M4 7h9M18 7h2M4 17h2M11 17h9M15.5 4.8a2.2 2.2 0 1 0 0 4.4a2.2 2.2 0 1 0 0-4.4zM8.5 14.8a2.2 2.2 0 1 0 0 4.4a2.2 2.2 0 1 0 0-4.4z",
	&"close": "M6 6l12 12M18 6L6 18",
	&"minus": "M5 12h14",
	&"camera": "M3.5 7h11v10h-11zM14.5 11l6-3.5v9l-6-3.5",
	&"music": "M9 18V5.5L19 4v12|M6.5 15.5a2.6 2.6 0 1 0 0 5.2a2.6 2.6 0 1 0 0-5.2zM16.5 13.5a2.6 2.6 0 1 0 0 5.2a2.6 2.6 0 1 0 0-5.2z",
	&"ambience": "M4 8.5h9.5a2.5 2.5 0 1 0-2.4-3.2M4 12.5h13.5a2.7 2.7 0 1 1-2.6 3.5M4 16.5h6.5a2.3 2.3 0 1 1-2.2 3",
	&"clock": "M12 3.5a8.5 8.5 0 1 0 0 17a8.5 8.5 0 1 0 0-17zM12 7.5V12l3 2",
}

static var _icons: Dictionary[String, DPITexture] = {}


## The icon `id` of PATHS, `SIZE` units wide; white, for buttons to tint.
static func get_icon(id: StringName, color: Color = Color.WHITE) -> DPITexture:
	var key := id + color.to_html(false)
	if not _icons.has(key):
		assert(PATHS.has(id), "Studio: no icon %s" % id)
		var parts := PATHS[id].split("|")
		var body := ""
		if parts[0] != "":
			body += '<path d="%s" fill="none" stroke="#%s" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>' % [parts[0], color.to_html(false)]
		if parts.size() > 1:
			body += '<path d="%s" fill="#%s"/>' % [parts[1], color.to_html(false)]
		_icons[key] = _make(24.0, 24.0, SIZE / 24.0, body)
	return _icons[key]


## A sliding switch, for the theme.
static func make_switch(ground: Color, knob: Color, is_on: bool) -> DPITexture:
	var body := '<rect width="64" height="36" rx="18" fill="#%s"/><circle cx="%d" cy="18" r="12" fill="#%s"/>' % [ground.to_html(false), 46 if is_on else 18, knob.to_html(false)]
	return _make(64.0, 36.0, 1.0, body)


## The round knob of a slider, for the theme.
static func make_knob(fill: Color, edge: Color) -> DPITexture:
	return _make(32.0, 32.0, 1.0, '<circle cx="16" cy="16" r="13" fill="#%s" stroke="#%s" stroke-width="2.5"/>' % [fill.to_html(false), edge.to_html(false)])


static func _make(width: float, height: float, scale: float, body: String) -> DPITexture:
	return DPITexture.create_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s">%s</svg>' % [width, height, width, height, body], scale)
