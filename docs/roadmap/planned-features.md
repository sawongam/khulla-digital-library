# Planned features

> Status: **not started**. Requests from libraries running Khulla, written
> down so they can be picked up later without rediscovering the reasoning.
> Each section is self-contained: the need, the shape of a solution, what to
> build, and what is still undecided. Check the code paths named here before
> starting - they were accurate when this was written (schema v16).

| Feature | Size | Needs a migration | Blocked on |
| --- | --- | --- | --- |
| [Inventory audit (stocktake)](#1-inventory-audit-stocktake) | Large | Yes | Nothing - design pass first |
| [Cover art](#2-cover-art) | Medium | Yes | Storage decision |

---

## 1. Inventory audit (stocktake)

### The need

Over a few years a catalogue drifts away from the shelves. Copies go missing
without ever being checked out, get shelved in the wrong place, or come back
without anybody scanning them. A library needs a way to compare the records
against the room: walk the shelves, scan every barcode, and get a list of what
the catalogue thinks is there but is not, and what is there but the catalogue
does not know about.

This is a periodic job - once a year, or at the end of a school year - done
over days rather than in one sitting, often by more than one person, and
interrupted by normal desk work in between.

### What exists today

- Every copy has a unique `barcode` and a `status` (`available`, `onLoan`,
  `reserved`, `lost`, `damaged`) - `lib/features/catalog/copy/data/tables/copies.dart`,
  `lib/features/catalog/shared/domain/copy_status.dart`.
- Copies carry a `shelf`, so a pass can be split by shelf.
- Marking a copy lost, damaged or archived already exists, one at a time
  (`CopyCubit.markCopyLost`, `markCopyDamaged`, `archiveCopy`).
- `CirculationRepository.repairCopyStatuses()` reconciles a copy's status with
  its loan rows - the audit should run it first, so a stale status is not
  reported as a missing book.
- There is no camera scanning. Barcodes arrive from a USB/Bluetooth scanner
  acting as a keyboard, the way the check-out and return desks take them.

### Proposed shape

A new sub-feature, `features/catalog/audit/` (its own `data/` / `domain/` /
`presentation/`), reachable from the catalogue section.

1. **Start an audit.** Pick the scope: the whole library, or one or more
   shelves. Starting records who and when. Only one audit is open at a time.
2. **Scan.** A screen with one barcode field that stays focused, like the
   return desk. Each scan is saved immediately (an audit spans days and must
   survive closing the app). Feedback per scan:
   - known copy, expected here - quiet success, counter goes up;
   - known copy, but on loan / lost / archived - a warning row;
   - known copy, but its shelf is outside the audit's scope - a "misplaced"
     row with the shelf it belongs on;
   - unknown barcode - an error row;
   - already scanned - ignored, with a small note.
3. **Review.** Once the scanning is done, the result in sections:
   - **Missing**: in scope, `available` or `reserved`, not scanned.
   - **Found but recorded as out**: scanned while the record says on loan or
     lost - usually a return that was never scanned.
   - **Misplaced**: scanned in the wrong shelf scope.
   - **Unknown barcodes**: scanned, matching no copy.
4. **Act.** Bulk actions on the review:
   - mark selected missing copies `lost`;
   - check in "found but on loan" copies (the normal return path, so fines
     and holds behave as usual - ask before waiving);
   - restore "found but lost" copies to `available`;
   - move misplaced copies to the shelf they were found on, or leave them.
   Every bulk action confirms first and names how many copies it touches.
5. **Close** the audit. The results are kept, read-only, as a record, and can
   be exported to CSV.

### Data

Two new tables (bump `schemaVersion`, `make migrate`, fill in the step):

- `audits` - `id`, `started_at`, `started_by_staff_id`, `closed_at`,
  `scope` (shelves, or null for everything), `notes`.
- `audit_scans` - `id`, `audit_id`, `barcode` (raw text, because unknown
  barcodes must be kept), `copy_id` (nullable), `scanned_at`,
  `scanned_by_staff_id`. Unique on `(audit_id, barcode)`.

The review is a query over `copies` left-joined to `audit_scans`, not a
stored result: it stays correct while desk work goes on during the audit.

Rules (what counts as missing, what a bulk action may change) go in
`audit/domain/` as pure functions, per the data-layer rules in `CLAUDE.md`.

### Permissions

Scanning: anyone with `catalog: manage`. Bulk actions that change status:
`catalog: manage`; the check-in action also needs `circulation: manage`.

### Still to decide

- Can two people scan the same audit on different machines? Not without sync
  (see `docs/research/backend-sync-and-funding.md`). For now: one device per
  audit, and say so on screen.
- Should loans and returns be blocked while an audit is open? Probably not -
  the live query handles it - but the review must say "as of now".
- Should the shelf move be offered at all, or should staff just reshelve?

---

## 2. Cover art

### The need

A catalogue with covers is much faster to browse, and members (especially
younger ones) recognise a book by its cover before its title. Libraries ask
for covers on the title list, the title detail page, and anywhere a title is
picked (check-out, holds).

### What exists today

- No cover column on `titles` (`lib/features/catalog/title/data/tables/titles.dart`).
- The ISBN lookup on the title form already calls Open Library
  (`lib/features/catalog/title/data/open_library_isbn_lookup_data_source.dart`).
  Open Library also serves covers by ISBN
  (`https://covers.openlibrary.org/b/isbn/<isbn>-M.jpg`), so fetching one is
  cheap.
- Backups are the database file (native `VACUUM INTO`) or a walk over every
  table (web). Anything stored in the database is backed up for free; anything
  stored outside it is not.

### The constraint

Khulla is local-first with no backend (ADR 0001). That rules out the easy
answer - showing the Open Library image URL live:

- requests would leave the device every time a list is drawn;
- covers would disappear offline, which is when many of these libraries work;
- Open Library rate-limits cover requests by IP and asks that bulk use not
  hotlink *(verify the current limits on their covers API page)*.

So a cover has to be **fetched once and stored locally**.

### Proposed shape

1. **Fetch on lookup.** When the ISBN lookup on the title form succeeds, also
   fetch the medium cover. Show it in the form; save it with the title.
2. **Upload.** A "choose image" control on the title form for books with no
   ISBN or no cover online (photograph the cover). Crop to the cover's aspect
   ratio.
3. **Downscale before saving.** Resize to roughly 300 px on the long side,
   JPEG/WebP around 20-40 KB. Ten thousand covers is then around 300 MB at
   worst - large but workable - and most libraries are far smaller.
4. **Backfill.** A one-off action in settings: "Fetch covers for titles with
   an ISBN", throttled, resumable, showing progress. Off by default.
5. **Show** on the title detail header, the title card (compact), and
   optionally a small thumbnail column in the title list. Fall back to the
   format icon when there is no cover.

### Storage - the open decision

| Option | Backups | Web | Cost |
| --- | --- | --- | --- |
| BLOB column on `titles` | Included automatically | Works (sqlite3-wasm) | Every title row read gets heavier unless list queries never select it |
| Separate `title_covers (title_id, image, updated_at)` table | Included automatically | Works | One more table; list queries untouched |
| Files beside the database | Not included - backup format must change | No filesystem on web | Two places to keep consistent |

Recommendation: the **separate `title_covers` table**. Covers stay inside the
backup, the web build works unchanged, and title list queries do not pay for
image bytes. The web backup walks `allTables`, so it picks the table up with
no change; check the backup file size on a large catalogue before shipping.

### Still to decide

- Image format and size limit. Flutter decodes JPEG and WebP itself on every
  target, so the choice is about file size and how fast the backfill runs.
- Whether the backfill should be offered at all on the web build, where the
  catalogue lives in browser storage that may be evicted.
- A setting to turn covers off entirely, for libraries on slow machines or
  with tight disk space.
- Attribution: whether to credit Open Library where a fetched cover is shown.
