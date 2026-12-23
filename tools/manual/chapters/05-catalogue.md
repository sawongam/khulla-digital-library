# The catalogue

![The titles list.](../../../docs/screenshots/catalog.png)

## Titles and copies

Khulla splits every book into two kinds of record:

- A **title** is the work itself: *Muna Madan* by Laxmi Prasad Devkota. You create it once.
- A **copy** is one physical book on your shelf, with its own barcode. If you own four *Muna Madan*, that is one title with four copies.

Members borrow copies, not titles. That is how four people can have *Muna Madan* at the same time while a fifth waits in the queue.

So adding stock is always two steps: find or create the title, then add a copy for each physical book.

> [!TIP]
> Search before you add. If the title is already in the catalogue, add copies to it rather than creating it a second time. A duplicate title splits the book's loan history in two and makes your reports count it twice.

## Title formats

**Catalogue → Titles → Manage title formats**

A format says what kind of item a title is. Khulla starts with Book, Journal and Other. Add your own, for example Magazine, Map or DVD. Formats show on the title form, as a filter on the titles list, and in the reports.

Removing a format takes it off the list for new titles; titles that already use it keep it. You must always keep at least one format.

## Adding a title

**Catalogue → Titles → Add a title**

| Field | Required | Notes |
| --- | --- | --- |
| Title | Yes | |
| Author | Yes | Type authors the same way every time (always *Devkota, Laxmi Prasad* or always *Laxmi Prasad Devkota*). Search only finds the spelling you typed. |
| Format | Yes | Book, Journal, and so on. |
| ISBN | No | The 10- or 13-digit number on the back cover or the barcode above it. |
| Publisher, Year published, Edition, Pages, Language | No | |
| Description | No | A short summary or a note on contents. |
| Shelf location | No | Where copies of this title live, for example *A-3* or *891.49 DEV*. Each copy uses this unless you give it its own. |
| Replacement cost | No | What it costs to replace one copy. Useful to know when charging for a lost book. |
| Initial copies | | How many copies to create now. Each gets the next barcode automatically. |
| Lendable | On | Turn off for reference books that must stay in the library, such as dictionaries. A title that isn't lendable can't be checked out or reserved. |

Press **Save title**.

### Filling in details from the ISBN

If the computer is online, type or scan the ISBN and press **Look up**. Khulla asks Open Library for the book's details and fills in any fields that are still empty. It never overwrites what you already typed. Check the result before saving: online records are sometimes incomplete or wrong.

If Khulla can't find the book, or you're offline, fill the fields in by hand. Many older and locally published books have no ISBN. Leave the field blank rather than making a number up.

> [!TIP]
> When you have a pile of identical books, set **Initial copies** to the number in the pile. Khulla creates them all at once with consecutive barcodes, and you can print all their labels together.

## Importing a list from a spreadsheet

**Catalogue → Titles → Import**

If your books are already in Excel, Google Sheets or another spreadsheet, bring them all in at once instead of typing them. Khulla reads Excel files (`.xlsx`) and CSV files. From Google Sheets, use **File → Download** and pick either one.

1. **Prepare the file.** Keep one row of column names above the books. Your own names are fine. **Get a template** saves an empty file with every column Khulla can use.
2. **Choose a file.** Khulla opens it and matches the columns it recognises.
3. **Match your columns.** Check each match, and pick the column yourself where Khulla didn't. Only **Title** is required. Columns listed under *Not imported* are left out, because Khulla has nowhere to keep them.
4. **Check before you import.** You see how many titles and copies will be added, the first few books, and the rows that need a look. Nothing has been saved yet.
5. Press **Import**.

There are two ways to record several copies of a book:

- a **Number of copies** column, or
- one row for each copy, as in an accession register. Rows for the same book become one title with several copies.

If your books already carry accession numbers, match that column to **Accession number**. Each number becomes the copy's barcode. Copies without one get the next barcode automatically.

Rows with no title are skipped, and so are books that are already in the catalogue. That makes it safe to correct a file and import it again: only what is new is added. It doesn't change books you imported earlier, so edit those in Khulla.

> [!TIP]
> Export a backup before a large import. If you matched the wrong columns, restoring it is quicker than correcting hundreds of titles. See [Backups](09-backups.md).

## The titles list

Each row shows the title, author, ISBN, publisher, year, how many copies are on the shelf out of how many you own, and how many times it has been borrowed.

Useful filters:

- **Not borrowed** finds titles nobody has borrowed in the last 6 months, 1, 2 or 3 years. Good for weeding the collection.
- **Copies** finds titles where you own more than a given number of copies.
- **Archived** shows titles you have archived.

**Export CSV** saves the list as a spreadsheet file. It exports what is on screen, so search or filter first if you only want part of the catalogue.

## A title's page

Click a title to open it. You'll see:

- **Overview**: the details from the form, and whether it may be lent.
- **Copies**: every copy with its barcode, shelf and status. A copy that is out shows who has it and when it is due.
- **Loan history**: who has borrowed this title, most recent first.

From here you can edit the title, **Add a copy** (one or several), archive it, or delete it.

## Copies

**Catalogue → Copies** lists every physical book in the library.

To add a copy on its own, press **Add a copy**, choose the title, and press **Add copy**. Leave **Barcode** blank to get the next number automatically, or type the number if the book already has a sticker you want to keep. Every barcode must be unique. **Shelf** is only needed if this copy is kept somewhere other than the title's usual shelf. **Notes** is for anything about this particular book, such as *water damage on cover*.

### Copy status

| Status | Meaning |
| --- | --- |
| Available | On the shelf, can be borrowed. |
| On loan | Checked out to a member. |
| Reserved | Set aside on the hold shelf for one member. |
| Lost | Marked lost. Can't be borrowed. |
| Damaged | Marked damaged. Can't be borrowed. |

Khulla changes the status by itself as books go out and come back. You only set it by hand for lost and damaged books.

### Copy actions

Open the menu on a copy's row:

| Action | What it does |
| --- | --- |
| Edit | Change the barcode, shelf or notes. |
| Mark as lost | The copy can no longer be borrowed. |
| Mark as damaged | The copy can no longer be borrowed. |
| Withdraw from stock | For a book you've thrown away, sold or given away. It disappears from the catalogue but its loan history is kept. Find it again with the **Archived** filter, where **Restore** brings it back. |

A copy that is on loan can't be marked lost or damaged. Take it back at the return desk first (see [A borrower lost a book](07-circulation.md#a-borrower-lost-a-book)).

> [!NOTE]
> Lost and damaged can't be undone yet. If a lost book turns up, or a damaged one is repaired, withdraw the old copy and add the book again as a new copy with a new barcode label.

## Removing a title

You have two options:

- **Archive** hides the title, and all its copies, from the catalogue and from search. Nothing is deleted, and you can bring it back from the **Archived** filter with **Restore title**. A title can't be archived while any of its copies is on loan or waiting on the hold shelf.
- **Delete title** removes it for good. Khulla only lets you delete a title that has no copies at all (withdrawn copies count). Use it to clean up a title created by mistake.

### If you created the same title twice

Copies can't be moved from one title to another yet. What to do depends on whether the duplicate has copies:

- **No copies:** delete the duplicate.
- **Has copies:** add the same number of copies to the title you're keeping, and print and stick the new labels over the old ones. Then archive the duplicate. Its loan history stays in the archive.

## Labels and barcodes

**Catalogue → Labels and barcodes**

![The label screen with one copy queued and a preview of its sticker.](../../../docs/screenshots/barcode.png)

Print barcode stickers for your copies here so the desk can scan them instead of typing.

1. **Queue the copies.** Click in the **Barcode** box and scan or type a barcode, then press Enter. To queue many at once, choose **Paste a list** and paste barcodes one per line, for example from a spreadsheet. Khulla tells you how many it queued and how many it couldn't find.
2. **Set the number of labels** for each copy with the + and − buttons, if you need more than one.
3. **Choose the sticker size** to match your label sheets: Small (38 × 21 mm), Medium (63 × 38 mm) or Large (99 × 57 mm).
4. **Choose what to print** next to the barcode: the title, the author, the shelf mark, the library name.
5. **Check the preview**, especially that a long title still fits.
6. **Print sheet.**

**Remove from the queue** takes one row out; **Clear the queue** empties it.

> [!TIP]
> Before using real label sheets, print one page on plain paper and hold it against a label sheet to check that it lines up. Then scan one printed barcode to make sure your scanner reads it.

## Using a barcode scanner

Khulla needs no driver and no setup for a scanner. Any USB scanner that acts like a keyboard works.

1. Plug the scanner in.
2. Test it in Notepad or any text editor. Scanning a barcode should type the number and then move to a new line.
3. If it types the number but doesn't move to a new line, the scanner isn't sending Enter. Its own manual explains how to turn that on, usually by scanning a setup barcode printed in the manual.
4. In Khulla, click into the barcode box first, then scan.

Every barcode box in Khulla (check out, return, labels, searches) accepts a scan. If a sticker won't scan, type the number and press Enter.
