#!/usr/bin/env python3
"""MCP server: lets an AI agent write screenplays for the studio and film them.

    python Tools/mcp_server.py [--godot path/to/godot]

Speaks the Model Context Protocol over stdin and stdout, both the current
stateless revision and the older ones that begin with `initialize`. Every
answer comes from the engine (Tools/agent_bridge.gd, run once per call;
Tools/film_job.py while it films), so new words of the engine are there without a change here. Needs Python 3.9+
and Godot, nothing else. See Docs/systems/screenplay_agents.md.
"""

import argparse
import glob
import json
import os
import shutil
import subprocess
import sys
import tempfile

from film_job import FilmJob

PROJECT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SERVER = {"name": "falemag-studio", "version": "1.0.0"}
MODERN = "2026-07-28"
LEGACY = ["2025-11-25", "2025-06-18", "2025-03-26", "2024-11-05"]
META = "io.modelcontextprotocol/"
ENGINE_TIMEOUT_SEC = 90
CACHE_MS = 60000
# Where people unpack Godot, as Tools/build_and_test looks for it.
GODOT_PLACES = [
    "C:/Godot/**/Godot_v4.7*_console.exe", "C:/Program Files/Godot/**/Godot_v4.7*_console.exe",
    "~/Downloads/**/Godot_v4.7*_console.exe", "~/Desktop/**/Godot_v4.7*_console.exe",
    "~/Godot/**/Godot_v4.7*_linux.x86_64", "/opt/godot/**/Godot_v4.7*_linux.x86_64",
    "/Applications/Godot.app/Contents/MacOS/Godot",
]
INSTRUCTIONS = (
    "Falemag's studio performs short 2D films from a screenplay in JSON. The films are in Vietnamese. Call get_guide first: it has the form, "
    "every allowed word and how to write well. Start from a template when one fits, call check_screenplay until there are no "
    "problems, then save_screenplay; the script then appears in the studio (Xưởng phim). When the user wants the video, call export_film "
    "with the saved name, then check_export until it is done, and tell the user the file's path."
)
SCREENPLAY = {"type": "object", "description": "The whole screenplay, in the form get_guide describes"}
NAME = {"type": "string", "pattern": "^[A-Za-z0-9_-]{1,60}$", "description": "File name without ending: letters without marks, digits, _ and -"}
# How long check_export waits for the end; clients give up after about a minute.
EXPORT_WAIT_SEC = 20
FILM_SIZES = [1080, 2160, 1440, 720, 360]


def tool(op, title, description, properties=None, required=(), read_only=True):
    return {
        "op": op,
        "title": title,
        "description": description,
        "inputSchema": {"type": "object", "properties": properties or {}, "required": list(required), "additionalProperties": False},
        "annotations": {"readOnlyHint": read_only, "destructiveHint": not read_only, "openWorldHint": False},
    }


TOOLS = {
    "get_guide": tool("guide", "How to write a screenplay", "How to write a screenplay: the JSON form, the rules and every allowed word. Read this first."),
    "list_words": tool(
        "catalog", "Words of the engine", "The words the engine knows with their ids: characters' traits, actions, places, effects, sounds, voices...",
        {"tables": {"type": "array", "items": {"type": "string"}, "description": "Only these, such as [\"actions\", \"effects\"]; all when left out"}},
    ),
    "list_templates": tool("templates", "List of templates", "Ready-made short films to start from, and when each fits."),
    "read_template": tool("template", "Read a template", "A template as screenplay JSON, to change and fill in.", {"id": {"type": "string"}}, ["id"]),
    "check_screenplay": tool(
        "check", "Check a screenplay", "Reads a screenplay as the studio does: every problem with its place, or the film's length and scenes.",
        {"screenplay": SCREENPLAY}, ["screenplay"],
    ),
    "list_screenplays": tool("list", "Screenplays on this computer", "The screenplays in the studio on this computer."),
    "read_screenplay": tool("read", "Read a screenplay", "A screenplay of the studio as JSON.", {"name": NAME}, ["name"]),
    "save_screenplay": tool(
        "save", "Save to the studio", "Saves a screenplay without problems to the studio. Replaces an existing one only with overwrite.",
        {"name": NAME, "screenplay": SCREENPLAY, "overwrite": {"type": "boolean", "description": "Only when the user wants the old one replaced"}},
        ["name", "screenplay"], read_only=False,
    ),
    "export_film": tool(
        "film", "Export a film as MP4",
        "Starts making the video (MP4 with voices, music and sounds) of a saved screenplay on this computer, and answers at once. It takes about as long "
        "as the film or longer: follow it with check_export. One film at a time. Tall, wide 16:9 or square comes from the screenplay's own frame.",
        {"name": NAME, "size": {"type": "integer", "enum": FILM_SIZES, "description": "Pixels of the shorter side; 1080 when left out, 2160 is 4K, 360 for a quick look"},
         "studio_voices": {"type": "boolean", "description": "Have ElevenLabs read the lines of \"-emotions\" voices, which costs credits. Only when the user has approved the final words and asked for it; otherwise other voices stand in for them"}},
        ["name"], read_only=False,
    ),
    "check_export": tool(None, "Progress of the export", "How far the film is: waits up to %d seconds for its end, then gives the percentage or the file's path. Call it again until the state is done, failed or cancelled." % EXPORT_WAIT_SEC),
    "cancel_export": tool(None, "Stop the export", "Stops the film being made and removes the unfinished file.", read_only=False),
}
# uri: (operation, key of the answer that is the text or None for all, name, type)
RESOURCES = {
    "falemag://guide": ("guide", "guide", "Guide for agents", "text/markdown"),
    "falemag://catalog": ("catalog", None, "Words of the engine", "application/json"),
    "falemag://schema": ("schema", None, "JSON Schema of a screenplay", "application/schema+json"),
}


class RpcError(Exception):
    def __init__(self, code, message, data=None):
        super().__init__(message)
        self.code, self.data = code, data


class EngineError(Exception):
    pass


def find_godot(given):
    for name in (given, os.environ.get("GODOT"), "godot"):
        if name and shutil.which(name):
            return shutil.which(name)
    for place in GODOT_PLACES:
        found = sorted(glob.glob(os.path.expanduser(place), recursive=True))
        if found:
            return found[-1]
    return None


def ask_engine(godot, op, arguments):
    if godot is None:
        raise EngineError("Godot 4.7 was not found. Set the GODOT environment variable or add --godot <path>.")
    with tempfile.TemporaryDirectory() as folder:
        request, answer = os.path.join(folder, "request.json"), os.path.join(folder, "answer.json")
        with open(request, "w", encoding="utf-8") as file:
            json.dump({**arguments, "op": op}, file, ensure_ascii=False)
        command = [godot, "--headless", "--path", PROJECT, "--script", "res://Tools/agent_bridge.gd", "--", request, answer]
        try:
            # Its own stdin: the engine must not read the client's messages.
            result = subprocess.run(
                command, stdin=subprocess.DEVNULL, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=ENGINE_TIMEOUT_SEC,
            )
        except subprocess.TimeoutExpired:
            raise EngineError("Godot did not answer within %d seconds." % ENGINE_TIMEOUT_SEC)
        except OSError as error:
            raise EngineError("Godot could not be run: %s" % error)
        if not os.path.exists(answer):
            print(result.stdout + result.stderr, file=sys.stderr)
            raise EngineError("Godot could not read the project. Open it in Godot once so that its assets are imported, then try again.")
        with open(answer, encoding="utf-8") as file:
            return json.load(file)


class Exports:
    """The one film this server is making, or made last."""

    def __init__(self, folder=""):
        self.folder = folder
        self.job = None

    def start(self, godot, arguments):
        if self.job is not None and self.job.is_running():
            raise EngineError("A film is being made already. Wait for it with check_export, or stop it with cancel_export.")
        size = arguments.get("size", FILM_SIZES[0])
        if size not in FILM_SIZES:
            raise EngineError("size must be one of %s." % ", ".join(map(str, FILM_SIZES)))
        found = ask_engine(godot, "film", {"name": arguments["name"]})
        if "error" in found or found.get("problems"):
            return {"error": "The screenplay is not ready to film.", **found}
        try:
            self.job = FilmJob(godot, PROJECT, found.pop("text"), size, self.folder, arguments.get("studio_voices") is True)
        except OSError as error:
            raise EngineError("Could not run Godot: %s" % error)
        return {**self.job.answer, **found}

    def check(self, wait_seconds):
        return self._need_job().look(wait_seconds)

    def cancel(self):
        return self._need_job().cancel()

    def _need_job(self):
        if self.job is None:
            raise EngineError("No film has been started. Call export_film first.")
        return self.job


EXPORTS = Exports()


def call_tool(godot, params):
    known = TOOLS.get(params.get("name"))
    if known is None:
        raise RpcError(-32602, "Unknown tool: %s" % params.get("name"))
    arguments = params.get("arguments") or {}
    missing = [key for key in known["inputSchema"]["required"] if key not in arguments]
    try:
        if missing:
            raise EngineError("Missing: %s." % ", ".join(missing))
        answer = run_tool(godot, params["name"], known["op"], arguments)
    except EngineError as error:
        answer = {"error": str(error)}
    text = answer["guide"] if "guide" in answer else json.dumps(answer, ensure_ascii=False)
    return {"content": [{"type": "text", "text": text}], "isError": "error" in answer}


def run_tool(godot, name, op, arguments):
    if name == "export_film":
        return EXPORTS.start(godot, arguments)
    if name == "check_export":
        return EXPORTS.check(EXPORT_WAIT_SEC)
    if name == "cancel_export":
        return EXPORTS.cancel()
    return ask_engine(godot, op, arguments)


def read_resource(godot, params):
    uri = params.get("uri")
    if uri not in RESOURCES:
        raise RpcError(-32602, "Resource not found: %s" % uri, {"uri": uri})
    op, key, _name, mime = RESOURCES[uri]
    try:
        answer = ask_engine(godot, op, {})
    except EngineError as error:
        raise RpcError(-32603, str(error))
    text = answer[key] if key else json.dumps(answer, ensure_ascii=False)
    return {"contents": [{"uri": uri, "mimeType": mime, "text": text}]}


def initialize(params):
    asked = params.get("protocolVersion")
    return {
        "protocolVersion": asked if asked in LEGACY else LEGACY[0], "capabilities": {"tools": {}, "resources": {}},
        "serverInfo": SERVER, "instructions": INSTRUCTIONS,
    }


def handle(godot, method, params):
    if method == "initialize":
        return initialize(params)
    if method == "ping":
        return {}
    if method == "server/discover":
        return {"supportedVersions": [MODERN], "capabilities": {"tools": {}, "resources": {}}, "instructions": INSTRUCTIONS}
    if method == "tools/list":
        return {"tools": [{"name": name, **{key: value for key, value in known.items() if key != "op"}} for name, known in TOOLS.items()]}
    if method == "tools/call":
        return call_tool(godot, params)
    if method == "resources/list":
        return {"resources": [{"uri": uri, "name": name, "mimeType": mime} for uri, (_op, _key, name, mime) in RESOURCES.items()]}
    if method == "resources/templates/list":
        return {"resourceTemplates": []}
    if method == "resources/read":
        return read_resource(godot, params)
    raise RpcError(-32601, "Method not found: %s" % method)


def answer_request(godot, method, params):
    """The result, with what the current revision adds when the client speaks it."""
    version = (params.get("_meta") or {}).get(META + "protocolVersion")
    if version is None:
        return handle(godot, method, params)
    if version != MODERN:
        raise RpcError(-32022, "Unsupported protocol version", {"supported": [MODERN], "requested": version})
    if method in ("initialize", "ping"):
        raise RpcError(-32601, "Method not found: %s" % method)
    result = {"resultType": "complete", **handle(godot, method, params), "_meta": {META + "serverInfo": SERVER}}
    if method != "tools/call":
        result.update(ttlMs=CACHE_MS, cacheScope="private")
    return result


def answer_message(godot, line):
    """The response to one line from the client, or None when it wants none."""
    try:
        message = json.loads(line)
    except ValueError:
        return {"jsonrpc": "2.0", "id": None, "error": {"code": -32700, "message": "Parse error"}}
    if not isinstance(message, dict) or not isinstance(message.get("method"), str):
        return {"jsonrpc": "2.0", "id": None, "error": {"code": -32600, "message": "Invalid request"}}
    if "id" not in message:
        return None
    params = message.get("params")
    response = {"jsonrpc": "2.0", "id": message["id"]}
    try:
        response["result"] = answer_request(godot, message["method"], params if isinstance(params, dict) else {})
    except RpcError as error:
        response["error"] = {"code": error.code, "message": str(error)}
        if error.data is not None:
            response["error"]["data"] = error.data
    except Exception as error:  # One bad request must not end the server.
        print("Screenplay: %s failed: %r" % (message["method"], error), file=sys.stderr)
        response["error"] = {"code": -32603, "message": "Internal error"}
    return response


def main():
    parser = argparse.ArgumentParser(description="MCP server for writing Falemag screenplays.")
    parser.add_argument("--godot", help="the Godot 4.7 program; else $GODOT, the PATH and the usual folders")
    parser.add_argument("--films", default="", help="the folder for exported films; else Falemag among the person's videos")
    arguments = parser.parse_args()
    godot = find_godot(arguments.godot)
    EXPORTS.folder = os.path.abspath(arguments.films) if arguments.films else ""
    # Windows would otherwise use its own code page and line ends.
    sys.stdin.reconfigure(encoding="utf-8", errors="replace")
    sys.stdout.reconfigure(encoding="utf-8", newline="\n")
    sys.stderr.reconfigure(encoding="utf-8")
    for line in sys.stdin:
        if line.strip():
            response = answer_message(godot, line)
            if response is not None:
                print(json.dumps(response, ensure_ascii=False), flush=True)


if __name__ == "__main__":
    main()
