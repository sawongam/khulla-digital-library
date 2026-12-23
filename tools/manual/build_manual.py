#!/usr/bin/env python3
# Copyright (c) 2026 Khulla Digital Library contributors.
# SPDX-License-Identifier: AGPL-3.0-only

"""Builds docs/khulla-user-manual.pdf from tools/manual/chapters/*.md.

Run with `make manual`. The chapters are joined into one self-contained HTML
page (fonts and images embedded), every internal link and image is checked,
and Chrome prints the page to PDF. The version on the cover comes from
pubspec.yaml.

The only third-party package is `markdown`. On first run the script makes a
private virtualenv under build/manual/ and installs it there, so nothing is
installed system-wide.
"""

from __future__ import annotations

import argparse
import base64
import datetime
import html
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

TOOL_DIR = Path(__file__).resolve().parent
ROOT = TOOL_DIR.parent.parent
CHAPTERS_DIR = TOOL_DIR / "chapters"
VENV_DIR = ROOT / "build" / "manual" / ".venv"


def _ensure_markdown() -> None:
    """Re-runs this script inside build/manual/.venv if `markdown` is missing."""
    try:
        import markdown  # noqa: F401
    except ModuleNotFoundError:
        if Path(sys.prefix).resolve() == VENV_DIR.resolve():
            sys.exit("Could not import markdown from build/manual/.venv. Delete that folder and retry.")
        python = VENV_DIR / ("Scripts/python.exe" if os.name == "nt" else "bin/python")
        if not python.exists():
            print("First run: installing the markdown package into build/manual/.venv")
            subprocess.run([sys.executable, "-m", "venv", str(VENV_DIR)], check=True)
            subprocess.run([str(python), "-m", "pip", "install", "-q", "markdown"], check=True)
        os.execv(str(python), [str(python), __file__, *sys.argv[1:]])


_ensure_markdown()

import markdown  # noqa: E402

CHAPTER_FILE = re.compile(r"^\d\d-[a-z0-9-]+\.md$")
ALERT = re.compile(r"^> \[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\n((?:>.*\n?)*)", re.MULTILINE)
ID_ATTR = re.compile(r'\sid="([^"]+)"')
HREF = re.compile(r'href="([^"]*)"')
IMG_SRC = re.compile(r'(<img\b[^>]*?\ssrc=")([^"]+)(")')
MIME = {
    ".png": "image/png",
    ".jpg": "image/jpeg",
    ".jpeg": "image/jpeg",
    ".svg": "image/svg+xml",
    ".webp": "image/webp",
    ".ttf": "font/ttf",
}
FONTS = [
    ("Poppins-Regular.ttf", 400, "normal"),
    ("Poppins-Italic.ttf", 400, "italic"),
    ("Poppins-Medium.ttf", 500, "normal"),
    ("Poppins-SemiBold.ttf", 600, "normal"),
    ("Poppins-Bold.ttf", 700, "normal"),
]


def github_slug(text: str, separator: str = "-") -> str:
    """The anchor GitHub gives a heading, so links work there and in the PDF."""
    text = re.sub(r"[^\w\- ]", "", text.strip().lower())
    return text.replace(" ", separator)


def _alert(m: re.Match[str]) -> str:
    """GitHub's `> [!NOTE]` callout, as a div the stylesheet can colour.

    Done on the source, because Python-Markdown merges two blockquotes that
    only a blank line separates.
    """
    kind = m[1]
    content = re.sub(r"^> ?", "", m[2], flags=re.MULTILINE)
    return (
        f'<div class="markdown-alert markdown-alert-{kind.lower()}" markdown="1">\n'
        f'<p class="markdown-alert-title">{kind.title()}</p>\n\n{content}\n</div>\n'
    )


class Chapter:
    def __init__(self, path: Path):
        self.path = path
        self.id = path.stem
        self.source = path.read_text(encoding="utf-8")
        md = markdown.Markdown(
            extensions=["tables", "sane_lists", "toc", "md_in_html"],
            extension_configs={"toc": {"slugify": github_slug}},
        )
        self.html = md.convert(ALERT.sub(_alert, self.source))
        tokens = md.toc_tokens
        self.title = tokens[0]["name"] if tokens and tokens[0]["level"] == 1 else None
        h2s = tokens[0]["children"] if self.title else tokens
        self.sections = [(t["id"], t["name"]) for t in h2s if t["level"] == 2]

    def anchor(self, slug: str) -> str:
        """Headings are prefixed with their chapter so ids never collide."""
        return f"{self.id}--{slug}"


def render(chapters: list[Chapter], problems: list[str]) -> str:
    by_id = {c.id: c for c in chapters}
    parts = []
    for chapter in chapters:
        name = chapter.path.name
        if chapter.title is None:
            problems.append(f"{name} does not start with a '# ' heading.")
        if "\u2014" in chapter.source:
            problems.append(f"{name} uses an em dash. Use a comma, colon, full stop or brackets.")

        body = ID_ATTR.sub(lambda m: f' id="{chapter.anchor(m[1])}"', chapter.html)

        def link(m: re.Match[str], chapter: Chapter = chapter) -> str:
            href = m[1]
            if href.startswith("#"):
                return f'href="#{chapter.anchor(href[1:])}"'
            target = re.fullmatch(r"(\d\d-[a-z0-9-]+)\.md(?:#(.*))?", href)
            if target is None:
                return m[0]
            other = by_id.get(target[1])
            if other is None:
                problems.append(f"{chapter.path.name} links to {target[1]}.md, which is not a chapter.")
                return m[0]
            return f'href="#{other.anchor(target[2]) if target[2] else other.id}"'

        body = HREF.sub(link, body)

        def image(m: re.Match[str], chapter: Chapter = chapter) -> str:
            src = m[2]
            if src.startswith(("data:", "http:", "https:")):
                return m[0]
            path = (chapter.path.parent / src).resolve()
            if not path.exists():
                problems.append(f"{chapter.path.name}: image {src} not found.")
                return m[0]
            return m[1] + data_uri(path) + m[3]

        body = IMG_SRC.sub(image, body)
        slug = chapter.id[3:]
        parts.append(f'<section id="{chapter.id}" class="chapter chapter-{slug}">\n{body}\n</section>')

    joined = "\n".join(parts)
    ids = set(ID_ATTR.findall(joined))
    for href in HREF.findall(joined):
        if href.startswith("#") and href[1:] not in ids:
            chapter_id, _, slug = href[1:].partition("--")
            problems.append(f"Link to #{slug} in {chapter_id}.md, which no heading has.")

    seen: dict[str, str] = {}
    for chapter in chapters:
        for _, name in ([(None, chapter.title)] if chapter.title else []) + chapter.sections:
            if name in seen:
                problems.append(
                    f'Heading "{name}" in {chapter.path.name} repeats one in {seen[name]}. Reword one of them.'
                )
            seen[name] = chapter.path.name
    return joined


def table_of_contents(chapters: list[Chapter]) -> str:
    items = []
    for chapter in chapters:
        if chapter.title is None:
            continue
        sections = " · ".join(
            f'<a href="#{chapter.anchor(sid)}">{html.escape(name)}</a>' for sid, name in chapter.sections
        )
        items.append(
            f'<li><a href="#{chapter.id}">{html.escape(chapter.title)}</a>'
            + (f'<span class="toc-sections">{sections}</span>' if sections else "")
            + "</li>"
        )
    return '<nav class="toc"><h2>Contents</h2><ol>' + "".join(items) + "</ol></nav>"


def page(version: str, toc: str, body: str) -> str:
    fonts_dir = ROOT / "packages/khulla_ui/assets/fonts/Poppins"
    font_faces = "\n".join(
        f'@font-face {{ font-family: "Poppins"; font-weight: {weight}; '
        f'font-style: {style}; src: url("{data_uri(fonts_dir / name)}"); }}'
        for name, weight, style in FONTS
    )
    css = (TOOL_DIR / "manual.css").read_text(encoding="utf-8")
    logo = data_uri(ROOT / "assets/images/logos/primary_full_logo.png")
    today = datetime.date.today().strftime("%B %Y")
    footer = f"Khulla Digital Library · User manual · version {version}"
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Khulla Digital Library: User manual, version {version}</title>
<style>
{font_faces}
@page {{ @bottom-left {{ content: "{footer}"; }} }}
{css}
</style>
</head>
<body>
<header class="cover">
  <img class="cover-logo" src="{logo}" alt="Khulla Digital Library">
  <h1 class="cover-title">User manual</h1>
  <p class="cover-subtitle">How to run your library with Khulla: the catalogue, members, the circulation desk, reports and backups.</p>
  <p class="cover-version">For Khulla version {version} · {today}</p>
  <p class="cover-note">Khulla is free, open-source software, released under the GNU Affero General Public License v3.0. khulladigitallibrary.com</p>
</header>
{toc}
<main>
{body}
</main>
</body>
</html>
"""


def find_chrome(explicit: str | None) -> str | None:
    for candidate in (explicit, os.environ.get("CHROME_PATH")):
        if candidate:
            return candidate
    for name in (
        "google-chrome",
        "google-chrome-stable",
        "chromium",
        "chromium-browser",
        "chrome",
        "microsoft-edge",
        "msedge",
    ):
        found = shutil.which(name)
        if found:
            return found
    known = [
        "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
        "/Applications/Chromium.app/Contents/MacOS/Chromium",
        "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",
    ]
    for base in filter(None, (os.environ.get(v) for v in ("ProgramFiles", "ProgramFiles(x86)", "LOCALAPPDATA"))):
        known += [
            f"{base}\\Google\\Chrome\\Application\\chrome.exe",
            f"{base}\\Microsoft\\Edge\\Application\\msedge.exe",
        ]
    for path in known:
        if Path(path).exists():
            return path
    # The Chromium that Playwright downloads, newest first.
    builds = sorted((Path.home() / ".cache/ms-playwright").glob("chromium-*/chrome-linux*/chrome"), reverse=True)
    return str(builds[0]) if builds else None


def print_pdf(chrome: str, html_file: Path, pdf: Path) -> None:
    pdf.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="khulla-manual-") as profile:
        result = subprocess.run(
            [
                chrome,
                "--headless",
                "--disable-gpu",
                "--no-first-run",
                f"--user-data-dir={profile}",
                "--no-pdf-header-footer",
                "--generate-pdf-document-outline",
                f"--print-to-pdf={pdf}",
                html_file.as_uri(),
            ],
            capture_output=True,
            text=True,
        )
    if result.returncode != 0 or not pdf.exists():
        sys.stderr.write(result.stdout + result.stderr)
        sys.exit(f"Chrome could not print the PDF (exit {result.returncode}).")


def data_uri(path: Path) -> str:
    mime = MIME.get(path.suffix.lower(), "application/octet-stream")
    return f"data:{mime};base64,{base64.b64encode(path.read_bytes()).decode()}"


def app_version() -> str:
    match = re.search(r"^version:\s*([0-9.]+)", (ROOT / "pubspec.yaml").read_text(), re.MULTILINE)
    if match is None:
        sys.exit("No version: line in pubspec.yaml.")
    return match[1]


def main() -> None:
    parser = argparse.ArgumentParser(description="Build the Khulla user manual PDF.")
    parser.add_argument("--out", type=Path, default=ROOT / "docs/khulla-user-manual.pdf", help="PDF to write")
    parser.add_argument(
        "--html", type=Path, default=ROOT / "build/manual/khulla-user-manual.html", help="HTML to write"
    )
    parser.add_argument("--html-only", action="store_true", help="write the HTML and stop")
    parser.add_argument("--chrome", help="Chrome, Chromium or Edge binary (or set CHROME_PATH)")
    args = parser.parse_args()

    chapters = [Chapter(p) for p in sorted(CHAPTERS_DIR.iterdir()) if CHAPTER_FILE.match(p.name)]
    if not chapters:
        sys.exit(f"No chapters found in {CHAPTERS_DIR}.")

    problems: list[str] = []
    body = render(chapters, problems)
    if problems:
        sys.exit("The manual has problems to fix first:\n" + "\n".join(f"  - {p}" for p in problems))

    version = app_version()
    args.html.parent.mkdir(parents=True, exist_ok=True)
    args.html.write_text(page(version, table_of_contents(chapters), body), encoding="utf-8")
    print(f"Wrote {args.html}")
    if args.html_only:
        return

    chrome = find_chrome(args.chrome)
    if chrome is None:
        sys.exit("No Chrome, Chromium or Edge found. Pass --chrome <path> or set CHROME_PATH.")
    print_pdf(chrome, args.html.resolve(), args.out.resolve())
    print(f"Wrote {args.out} (Khulla {version}, {len(chapters)} chapters)")


if __name__ == "__main__":
    main()
