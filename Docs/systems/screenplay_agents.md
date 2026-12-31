# Screenplays for agents

## Purpose

Lets other programs, AI agents above all, write films for the studio: a
[screenplay](screenplay.md) as JSON, templates to start from, a guide with
every word the engine knows, and an MCP server that checks, saves and films
scripts.

## Layer and files

- Layer: bridge, with pages in `Scenes/Studio/` and developer tools.
- Code, `Systems/Screenplay/`: `ScreenplayJsonReader` (JSON to text) and
  `ScreenplayJsonWriter` (text to JSON); `ScreenplayTemplates`;
  `ScreenplayCatalog` (words and JSON Schema); `ScreenplayAgentKit` (the files
  and the `.zip`).
- Pages: `ImportSheet` ("Nhập JSON"), `AgentSheet`
  ("Cho agent"); `TextFiles` opens and saves files on every platform.
- MCP: `Tools/mcp_server.py` answers the agent and runs
  `Tools/agent_bridge.gd` in Godot once for each call. To film, it runs
  `Tools/export_film.gd` beside itself (`Tools/film_job.py`).
- Depends on: [Screenplay](screenplay.md); the bridge also on
  [Stage](stage.md)'s timeline, for a film's length.

## The JSON form

```json
{
	"format": "falemag.screenplay", "version": 1,
	"title": "Kẻ giữ cửa ải", "frame": "dọc", "subtitles": true,
	"intro": "chung", "outro": true,
	"cast": [
		{"name": "Lan", "traits": ["nữ", "kiếm", "tóc dài đen"], "voice": "Mai Anh trầm"}
	],
	"scenes": [
		{
			"name": "Gặp nhau", "place": "đèo núi", "time": "đêm", "weather": "mưa", "transition": "cắt thẳng",
			"steps": [
				{"who": "Lan", "act": "vào", "spot": "trái"},
				{"who": "Lan", "say": "Có ai không?", "mood": "sợ"},
				{"effect": "sét", "target": "Lan", "together": true}
			]
		}
	]
}
```

A step has exactly one of `say`, `act`, `narrate`, `music`, `ambience`,
`sound`, `camera`,
`effect`, `crowd`, `prop`, `card`, `wait`, `note` (a remark) and `line` (a line of the text form,
for what JSON has no part for). `ScreenplayJsonReader.STEP_KEYS` lists what
each may have beside it; the full rules, in English, are in
`Data/Screenplay/agent_guide.md`, which is also what agents are given.

Values are words of the vocabulary or their ids (`"act": "act.attack"`).

`intro` and `outro` play a finished video before the first scene and after the
last (`Mở đầu:` and `Kết:` of the text form). `intro.falevon` and
`outro.falevon` ("chung") fit every film, and `true` means them: it
is the first of its kind in the vocabulary. Left out or `false` there is none.

`"x": 25` on an `act` is the text form's `chỗ 25`, where the studio writes a
dragged character; `spot` beside it is the side they come in from.

A `prop` step may have `way`, `target`, `hold`, `on`, `spot`, `x` and `color`:
`{"prop": "prop.lute", "target": "Lan", "hold": "hold.back"}`. See
[Props](props.md).

A `camera` step may have `target`, `prop` (for `shot.prop`), `angle`, `move`, `seconds`, `cut`, `zoom` and
`shift`: `{"camera": "shot.eyes", "target": "Lan", "angle": "angle.front",
"move": "move.push", "seconds": 4}`.

When a line says something JSON has no key for, the writer keeps it whole as a
`line` step, so nothing is lost before the key is added.

`ScreenplayJsonWriter.write(source, true)` writes the ids, which are in English.

Text stays the only truth. JSON is turned into lines and read by
`ScreenplayParser`, so there is one judge of what is right, and each problem
names its place: `scenes[0].steps[2]: Lan không biết làm "bay"`. Going to JSON
and back keeps the film, the writer's words and the remarks; blank lines and
the order of the film's settings are not kept.

## Templates

`Screenplays/Templates/<id>.txt`: a whole, playable script that begins with
`# Template: <title>` and `# Use when: <when it fits>`. Remarks inside say what to
change. Names, descriptions, remarks and scene names are in English, and agents
get the engine's words as ids; what is spoken or shown stays Vietnamese, since
the voices are. The studio, the agent kit and MCP all list this folder.

## The agent kit

"Cho agent" saves `falemag_agent_kit.zip`: `agent_guide.md` (enough on
its own for a chat that takes one text), `catalog.json`,
`screenplay.schema.json` and `templates/*.json`. It is made from the engine each time,
never stored, so it cannot be out of date.

## The web page

<https://nhatphucpham.github.io/fal-gaming/> is the guide as a page, enough to
give an agent as a link, and beside it the kit's files: `agent_guide.md`,
`catalog.json`, `screenplay.schema.json`, `templates/*.json` and the `.zip`.
The page is plain HTML, so an agent that only fetches it reads every word.
`Tools/export_agent_kit.gd` writes the files, `Tools/make_guide_site.py` the page;
CI does both on every run and publishes from `master`, so the page knows what
that engine knows ([Build](../build.md#guide-site)).

The studio itself was at this address before. A browser that kept it finds
another version in `version.txt`, drops its caches and loads the guide. Scripts
saved in that browser stay in its storage, but nothing shows them any more.

## MCP

Runs on a computer with this repository, Python 3.9+, Godot 4.7 and a project
imported once; no packages. Claude Code reads `.mcp.json` when opened in the
repository and asks before starting it. Set `FALEMAG_PYTHON` when Python is
not `python`, and `GODOT` when Godot is not on the PATH or in a usual folder.
Any other client, such as Claude Desktop (`claude_desktop_config.json`):

```json
{
	"mcpServers": {
		"falemag-studio": {
			"command": "python",
			"args": ["C:/path/to/fal-gaming/Tools/mcp_server.py", "--godot", "C:/Godot/Godot_v4.7.2-stable_win64_console.exe"]
		}
	}
}
```

| Tool | Answer |
| --- | --- |
| `get_guide` | The guide, with every word |
| `list_words` | Words and ids of some tables, or all |
| `list_templates`, `read_template` | The templates, one as JSON |
| `check_screenplay` | Problems, or the length and the scenes' starts |
| `list_screenplays`, `read_screenplay` | The studio's scripts on this computer |
| `save_screenplay` | Saves a script without problems for the studio to show; an existing one only with `overwrite` |
| `export_film` | Starts the video of a saved script, `size` 1080 (default), 2160 (4K), 1440, 720 or 360, and answers at once; with `studio_voices` ElevenLabs reads its lines, which costs credits |
| `check_export` | Waits up to 20 s for the end, then `state` and `percent`, or the file's `path` |
| `cancel_export` | Stops the video and removes the unfinished file |

A film is made as "Xuất phim" makes it ([Film export](film_export.md)) and
lands in the same folder, `Falemag` among the person's videos, or in the one
given with `--films`. It takes longer than a client waits for an answer, hence
the three tools. One film at a time. `lines_without_voice` counts the lines no
voice was found for, `elevenlabs_lines_read_by_stand_ins` those of ElevenLabs
voices nobody has bought ([Voice](voice.md)).

Resources: `falemag://guide`, `falemag://catalog`, `falemag://schema`.

The server speaks revision 2026-07-28 (stateless) and the older revisions that
begin with `initialize`, over stdio only. A script's name may hold only letters
without marks, digits, `_` and `-`, so that it stays in the studio's folder.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `ScreenplayJsonReader.read(json_text) -> Reading` | static method | `text` (empty when unreadable), `screenplay`, `problems` |
| `ScreenplayJsonReader.is_json(text) -> bool` | static method | Also inside the marks a chat puts around it |
| `ScreenplayJsonWriter.write(source, uses_ids = false) -> String` | static method | A script as JSON, a line for each step; the writer's words, or ids |
| `ScreenplayTemplates.list()`, `find(id)` | static methods | `Template`: `id`, `title`, `about`, `text` |
| `ScreenplayCatalog.describe(tables)`, `make_schema()` | static methods | The words; the JSON Schema |
| `ScreenplayAgentKit.make_files()`, `make_guide()`, `make_zip()` | static methods | The kit |
| `ImportSheet` | page | Signal `chosen(text)`: always the text form |

## How to extend

- A new word, or a whole new table, of the vocabulary: nothing to do. A new
  table also gets a line in `ScreenplayCatalog.USES`.
- A new kind of step or a new part of one: `ScreenplayJsonReader.STEP_KEYS` and
  `_write_step`, `ScreenplayJsonWriter._write_step`, `ScreenplayCatalog.make_schema`
  and the guide. Until then it goes through `line`.
- A template: a file in `Screenplays/Templates/`.
- An MCP tool: an entry in `TOOLS` of the server and an operation in the bridge.

## Tests

`Tests/screenplay_json_test.gd`: there and back, every word by phrase and id,
mistakes and their places, templates played to the end, catalog, kit, pages.
`Tests/mcp_server_test.py`: the server with a real engine, both protocol eras,
every tool; with `--films`, also a film and a cancelled one, which CI does on
Windows. `Tools/make_guide_site.py` stops when its page lacks a word or a
linked file. Not run by `Tools/build_and_test`, only by CI or by hand.

## Known limits

- MCP works only on the computer that has the project, not from a phone;
  there the kit or the web page and "Nhập JSON" do the work.
- An MCP call starts Godot, about a second each on a fast computer.
- Filming needs a screen to draw on. It goes on in the background: without a
  window on Windows, in a minimized one elsewhere. The export page of the app
  shows it and can stop it ("stopped_by" in the state). One film at a time on a
  computer, also with those the app makes. When the client closes the server, a film begun goes on to its end.
