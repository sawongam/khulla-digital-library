# User manual source

This folder holds the source of `docs/khulla-user-manual.pdf`. The PDF is the
only output that ships. Nothing here is meant for librarians to read directly.

```
tools/manual/
├── build_manual.py     # Markdown → HTML → PDF
├── manual.css          # page size, fonts, colours, footer
└── chapters/           # one Markdown file per chapter, in order
```

## Building

```sh
make manual
```

This writes `docs/khulla-user-manual.pdf` and a preview at
`build/manual/khulla-user-manual.html`. The version on the cover comes from
`pubspec.yaml`, so rebuild after a version bump.

You need Chrome, Chromium or Microsoft Edge to print the PDF. The script
looks for one on `PATH` and in the usual install folders. If yours is
elsewhere, point to it:

```sh
CHROME_PATH=/path/to/chrome make manual
```

To check the content without a browser, run
`python3 tools/manual/build_manual.py --html-only`.

The script needs Python 3 and the `markdown` package. The first run makes a
virtualenv at `build/manual/.venv` and installs `markdown` into it, so
nothing is installed system-wide. Delete that folder to reset it.

## Editing

- Chapters are GitHub-flavoured Markdown. A file's number sets its place in
  the manual: `05-catalogue.md` is chapter 5. To add a chapter, add a file
  with the next number. The contents page is generated.
- Each chapter starts with one `# ` heading.
- Link to another chapter by file name, the same way you would on GitHub:
  `[Backups](09-backups.md)` or `[Moving](09-backups.md#moving-to-a-new-computer)`.
- Screenshots live in `docs/screenshots/`, so a chapter references them as
  `../../../docs/screenshots/<name>.png`. Put the caption in the alt text.
- Callouts use GitHub's syntax: `> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`,
  `> [!WARNING]`. Use them sparingly.

The build stops, and lists what to fix, when:

- a link points to a chapter or heading that doesn't exist
- an image file is missing
- two `#` or `##` headings have the same text
- a chapter contains an em dash

## Writing for librarians

- Check every claim against the app. If code and manual disagree, the code
  is right: fix the manual, or report the bug.
- Start from the task ("Taking books back"), not the screen.
- Use the words the app shows, in **bold**, with the path to get there:
  **Circulation → Return**.
- Say who does what, in plain words. Short sentences.
- When something doesn't work yet, say so and give the workaround. Keep the
  list in "Things Khulla can't do yet" (chapter 11) up to date.
