#!/usr/bin/env python3
"""Makes the web page of the JSON screenplay guide, which GitHub Pages shows.

    python3 -m pip install markdown==3.11.5
    python3 Tools/make_guide_site.py --godot path/to/godot build/site <version>

The folder gets the agent kit as the engine makes it (Tools/export_agent_kit.gd)
and index.html: the guide itself as plain HTML, so that an agent that only
fetches the link reads all of it, with links to the files.

The studio used to run at this address as an installed web app. version.txt
makes a copy of it that a browser kept drop its caches and load this page, and
the page removes the app's service worker. Scripts saved in that browser are
left alone.
"""

import argparse
import html
import pathlib
import re
import subprocess
import sys

import markdown

PROJECT = pathlib.Path(__file__).resolve().parent.parent
GUIDE = "agent_guide.md"
FILES = {
    GUIDE: "bản chữ của trang này",
    "catalog.json": "mọi từ engine biết",
    "screenplay.schema.json": "JSON Schema",
    "falemag_agent_kit.zip": "tất cả trong một tệp",
}

PAGE = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Falemag: hướng dẫn viết kịch bản JSON</title>
<meta name="description" content="How to write a JSON screenplay for the Falemag studio, with every word it knows.">
<link rel="alternate" type="text/markdown" href="agent_guide.md">
<style>
:root {{ color-scheme: light dark; --text: #23201c; --soft: #6a6259; --page: #fbf8f3; --box: #f1ebe1; --line: #ddd3c4; --link: #9a3b1e; }}
@media (prefers-color-scheme: dark) {{ :root {{ --text: #ece6dc; --soft: #a99f92; --page: #1b1916; --box: #282520; --line: #3d3831; --link: #f0a37f; }} }}
* {{ box-sizing: border-box; }}
html {{ -webkit-text-size-adjust: 100%; }}
body {{ margin: 0 auto; max-width: 52rem; padding: 1.5rem 1rem 4rem; background: var(--page); color: var(--text); font: 1rem/1.6 system-ui, sans-serif; overflow-wrap: break-word; }}
a {{ color: var(--link); }}
h1 {{ font-size: 1.7rem; line-height: 1.25; }}
h2 {{ margin-top: 2.5rem; padding-top: 1rem; border-top: 1px solid var(--line); font-size: 1.35rem; }}
h3 {{ margin-top: 2rem; font-size: 1.1rem; }}
code {{ padding: .1em .3em; border-radius: 4px; background: var(--box); font-size: .88em; }}
pre {{ overflow-x: auto; padding: .9rem; border-radius: 8px; background: var(--box); line-height: 1.45; }}
pre code {{ padding: 0; background: none; font-size: .82rem; }}
.table {{ overflow-x: auto; }}
table {{ width: 100%; min-width: 36rem; border-collapse: collapse; font-size: .92rem; }}
th, td {{ padding: .5rem; border-bottom: 1px solid var(--line); text-align: left; vertical-align: top; }}
li {{ margin: .2rem 0; }}
.files, .contents {{ padding: .9rem 1rem; border-radius: 8px; background: var(--box); }}
.files p, .files ul {{ margin: .3rem 0; }}
.contents {{ margin-top: 1rem; }}
.contents ul {{ margin: .3rem 0; padding-left: 1.2rem; }}
summary {{ cursor: pointer; font-weight: 600; }}
</style>
</head>
<body>
<header class="files" lang="vi">
<p><strong>Hướng dẫn viết kịch bản JSON cho Xưởng phim Falemag.</strong> Đưa link trang này cho AI, nhận JSON về rồi dán vào mục Nhập JSON của app.</p>
<ul>
{files}
</ul>
<p>Mẫu: {templates}</p>
</header>
<details class="contents"><summary lang="vi">Mục lục</summary>
{contents}
</details>
<main>
{guide}
</main>
<script>
// The studio was installed from this address once: its worker and caches go.
if (navigator.serviceWorker) {{
	navigator.serviceWorker.getRegistrations().then(function (all) {{ all.forEach(function (one) {{ one.unregister(); }}); }}).catch(function () {{}});
}}
if (window.caches) {{
	caches.keys().then(function (keys) {{ keys.forEach(function (key) {{ caches.delete(key); }}); }}).catch(function () {{}});
}}
</script>
</body>
</html>
"""


def make_page(folder: pathlib.Path) -> str:
    renderer = markdown.Markdown(extensions=["tables", "fenced_code", "sane_lists", "toc"], extension_configs={"toc": {"toc_depth": "2-3"}})
    guide = renderer.convert((folder / GUIDE).read_text(encoding="utf-8"))
    guide = guide.replace("<table>", '<div class="table"><table>').replace("</table>", "</table></div>")
    templates = sorted(path.name for path in (folder / "templates").glob("*.json"))
    return PAGE.format(
        files="\n".join(f'<li><a href="{name}">{name}</a>: {html.escape(about)}</li>' for name, about in FILES.items()),
        templates=", ".join(f'<a href="templates/{name}">{name}</a>' for name in templates),
        contents=renderer.toc, guide=guide)


def check(folder: pathlib.Path, page: str) -> None:
    """Stops a page that lost something: every word and every link."""
    text = html.unescape(re.sub(r"<[^>]+>", "", page))
    for word in re.findall(r"^- `([^`]+)`: ", (folder / GUIDE).read_text(encoding="utf-8"), re.MULTILINE):
        if word not in text:
            sys.exit(f"make_guide_site: the page lacks {word}")
    for link in re.findall(r'href="([^"#]+)"', page):
        if not (folder / link).is_file():
            sys.exit(f"make_guide_site: {link} does not exist")
    if "templates/" not in page or "{{" in text:
        sys.exit("make_guide_site: the guide or its templates are incomplete")


def main() -> None:
    parser = argparse.ArgumentParser(description="Makes the web page of the JSON screenplay guide.")
    parser.add_argument("--godot", required=True)
    parser.add_argument("folder", type=pathlib.Path)
    parser.add_argument("version", help="what this page is told apart by, the commit in CI")
    arguments = parser.parse_args()
    folder = arguments.folder.resolve()
    if folder.exists() and any(folder.iterdir()):
        sys.exit(f"make_guide_site: {folder} is not empty")
    folder.mkdir(parents=True, exist_ok=True)
    subprocess.run([arguments.godot, "--headless", "--path", str(PROJECT), "--script", "res://Tools/export_agent_kit.gd", "--", str(folder)], check=True)
    page = make_page(folder)
    check(folder, page)
    (folder / "index.html").write_text(page, encoding="utf-8")
    (folder / "version.txt").write_text(arguments.version + "\n", encoding="utf-8")
    print(f"make_guide_site: {folder / 'index.html'} made for {arguments.version}")


if __name__ == "__main__":
    main()
