#!/usr/bin/env python3
"""Test of Tools/mcp_server.py with a real engine: both protocol eras, every
tool, mistakes, and that nothing but messages reaches stdout.

    python3 Tests/mcp_server_test.py --godot path/to/godot

Saves one script to the studio's folder and removes it again.
"""

import argparse
import json
import os
import subprocess
import sys

PROJECT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPT_NAME = "mcp_server_test_script"
MODERN = {"_meta": {"io.modelcontextprotocol/protocolVersion": "2026-07-28", "io.modelcontextprotocol/clientCapabilities": {}}}


class Client:
    def __init__(self, godot):
        command = [sys.executable, os.path.join(PROJECT, "Tools", "mcp_server.py")] + (["--godot", godot] if godot else [])
        self.server = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, encoding="utf-8")
        self.last_id = 0

    def send(self, line):
        self.server.stdin.write(line + "\n")
        self.server.stdin.flush()

    def request(self, method, params=None):
        self.last_id += 1
        self.send(json.dumps({"jsonrpc": "2.0", "id": self.last_id, "method": method, "params": params or {}}, ensure_ascii=False))
        response = json.loads(self.server.stdout.readline())
        assert response["id"] == self.last_id, response
        return response

    def call(self, tool, /, **arguments):
        result = self.request("tools/call", {"name": tool, "arguments": arguments})["result"]
        text = result["content"][0]["text"]
        return result["isError"], json.loads(text) if text.startswith("{") else text


def test_protocol(client):
    hello = client.request("initialize", {"protocolVersion": "2025-06-18", "capabilities": {}, "clientInfo": {"name": "test", "version": "1"}})["result"]
    assert hello["protocolVersion"] == "2025-06-18" and "tools" in hello["capabilities"], hello
    client.send('{"jsonrpc": "2.0", "method": "notifications/initialized"}')
    assert client.request("ping")["result"] == {}
    found = client.request("server/discover", MODERN)["result"]
    assert found["resultType"] == "complete" and found["supportedVersions"] == ["2026-07-28"], found
    listed = client.request("tools/list", MODERN)["result"]
    assert listed["resultType"] == "complete" and "ttlMs" in listed and len(listed["tools"]) == 8, listed
    assert "resultType" not in client.request("tools/list")["result"]
    old = {"_meta": {"io.modelcontextprotocol/protocolVersion": "1900-01-01"}}
    assert client.request("tools/list", old)["error"]["code"] == -32022
    assert client.request("no/such")["error"]["code"] == -32601
    assert client.request("tools/call", {"name": "no_such"})["error"]["code"] == -32602
    client.send("rubbish")
    assert json.loads(client.server.stdout.readline())["error"]["code"] == -32700


def test_words(client):
    is_error, guide = client.call("get_guide")
    assert not is_error and "chém liên hoàn" in guide
    is_error, words = client.call("list_words", tables=["moods", "effects"])
    assert not is_error and list(words) == ["moods", "effects"], words
    assert client.call("list_words", tables=["nothing"])[0]
    assert list(client.call("list_words", tables="moods")[1]) == ["moods"]
    schema = client.request("resources/read", {"uri": "falemag://schema"})["result"]["contents"][0]
    assert json.loads(schema["text"])["type"] == "object"
    assert client.request("resources/read", {"uri": "falemag://nothing"})["error"]["code"] == -32602


def test_writing(client):
    templates = client.call("list_templates")[1]["templates"]
    film = client.call("read_template", id=templates[0]["id"])[1]
    answer = client.call("check_screenplay", screenplay=film)[1]
    assert answer["valid"] and answer["estimated_seconds"] > 10, answer
    assert client.call("check_screenplay", screenplay=json.dumps(film))[1]["valid"], "JSON inside a string"
    assert film["frame"] == "ratio.tall", "a template speaks in ids"
    film["title"] = "Thử qua MCP"
    is_error, answer = client.call("save_screenplay", name=SCRIPT_NAME, screenplay=film)
    assert not is_error and answer["saved"], answer
    try:
        assert client.call("save_screenplay", name=SCRIPT_NAME, screenplay=film)[0], "nothing is replaced unasked"
        assert client.call("save_screenplay", name=SCRIPT_NAME, screenplay=film, overwrite=True)[1]["saved"]
        assert SCRIPT_NAME in [script["name"] for script in client.call("list_screenplays")[1]["screenplays"]]
        saved = client.call("read_screenplay", name=SCRIPT_NAME)[1]
        assert saved["title"] == film["title"] and len(saved["scenes"]) == len(film["scenes"]), saved
        assert client.call("check_screenplay", screenplay=saved)[1]["valid"]
    finally:
        os.remove(answer["path"])
    film["scenes"][0]["steps"].append({"who": "Không Ai", "act": "bay"})
    answer = client.call("check_screenplay", screenplay=film)[1]
    assert not answer["valid"] and answer["problems"][0].startswith("scenes[0].steps["), answer
    assert not client.call("save_screenplay", name=SCRIPT_NAME, screenplay=film)[1]["saved"]
    assert client.call("save_screenplay", name="../escape", screenplay=film)[0]
    assert client.call("check_screenplay")[0]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--godot")
    client = Client(parser.parse_args().godot)
    for test in (test_protocol, test_words, test_writing):
        test(client)
    client.server.stdin.close()
    assert client.server.wait(timeout=10) == 0
    print("mcp_server_test: OK")


if __name__ == "__main__":
    main()
