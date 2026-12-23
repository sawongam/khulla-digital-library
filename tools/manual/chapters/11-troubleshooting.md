# When something goes wrong

Khulla's messages say what stopped an action. Find the message below to see what to do.

## Starting up

| What you see | Why | What to do |
| --- | --- | --- |
| *The library database could not be opened.* | Another copy of Khulla has the file open, the disk is full, or the file is damaged. | Close any other Khulla window, check there's free disk space, then press **Try again**. If it keeps happening, restore your latest backup. |
| Khulla opens on the setup screen, but your library already existed | It is looking at a different catalogue: another Windows user account, another browser, or the browser's data was cleared. | Sign in to the computer as the usual user, or use the usual browser. If the data really is gone, restore a backup (choose **Restore from a backup instead**). |
| Khulla won't open after going back to an older version | A newer version has already updated the catalogue, and older versions refuse to open it so they can't damage it. | Install the newer version again. |
| *Loan rules have not been set up yet.* | The loan rules are missing. | An administrator opens **Settings → Loan rules** and presses **Save rules**. |

## Messages at the desk

| Message | What to do |
| --- | --- |
| *No copy matches that barcode.* | Check for a typo, or scan again. If the book was never added, add it as a copy of its title. |
| *That copy is not available to borrow.* | It is already out, or marked lost or damaged. Open it under **Catalogue → Copies** to see its status. |
| *That copy is being held for another member.* | It is on the hold shelf for someone else. Use another copy. |
| *Another member placed a hold on this title first.* | Someone is ahead in the queue. Check **Reservations** for this title. Cancel the earlier hold only if that member no longer wants it. |
| *That member has reached their borrowing limit.* | Take a book back first. If the limit itself is wrong, change it in the member's category. |
| *That member has overdue loans and cannot borrow until they are returned.* | Take the overdue books back first. If your library doesn't want this rule, an administrator turns off **Block members with overdue copies** in Loan rules. |
| *That member owes more in fines than the library allows for borrowing.* | Collect or waive some of the fines, or raise **Maximum fine before blocked** for their category. |
| *That member's membership has expired. Renew it first.* | Open the member and press **Renew membership**. |
| *That member is suspended and cannot borrow or place holds.* | An administrator or librarian opens the member and presses **Reinstate membership**, if appropriate. |
| *That member has been archived.* | Restore them from the **Archived** filter on the members list. |
| *That title is for reference only and cannot be lent.* | If that's wrong, edit the title and turn **Lendable** on. |
| *That title has been archived.* / *That copy has been archived.* | Restore it from the **Archived** filter if it should be lent again. |
| *That copy is already in the basket.* | It was scanned twice. Nothing to do. |
| *Choose a member first.* | Find the member before scanning books. |
| *That copy is not on loan.* (at the return desk) | Someone already returned it, or it was never checked out. Check the title's loan history, then shelve it. |
| *That loan has been renewed as many times as the rules allow.* | Take the book back. If your rules allow it, check it out to the member again. |
| *Another member is waiting for this title, so the loan cannot be renewed.* | Ask for the book back so the next member gets it. |
| *That loan has already been returned.* | A colleague took it back. Refresh the list. |
| *That member has reached their hold limit.* | Cancel a hold they no longer need, or raise **Holds per member** for their category. |
| *No copy of this title is on the shelf to set aside.* | Every copy is out. The hold will be filled when one comes back. |
| *That copy is on loan. Return it at the desk first.* | You tried to mark a borrowed copy lost or damaged. See [A borrower lost a book](07-circulation.md#a-borrower-lost-a-book). |
| *This copy is still on loan in the records, although it shows as available.* | An administrator runs **Settings → Backup and restore → Check records**. |
| *This build is the interface only - that action is not wired up yet.* | That button doesn't work yet. See [Things Khulla can't do yet](#things-khulla-cant-do-yet). |

## Messages when cataloguing

| Message | What to do |
| --- | --- |
| *Barcode ... already belongs to a copy of ...* | Every barcode must be unique. Leave the field blank to get a new number, or check whether this book was already added. |
| *Barcode ... belongs to an archived copy of ...* | The book was withdrawn earlier. Restore that copy from the **Archived** filter on the copies list instead of adding it again. |
| *That title still has copies and cannot be deleted.* | Archive the title instead. See [Removing a title](05-catalogue.md#removing-a-title). |
| *Return its copies before archiving this title.* | Wait until every copy is back and none is on the hold shelf. |
| *That doesn't look like an ISBN.* | An ISBN has 10 or 13 digits. Check it, or leave the field blank. |
| *No book found for that ISBN.* | Open Library doesn't know this book. Fill in the details by hand. |
| *That file could not be read.* (when importing) | Choose an Excel (`.xlsx`) or CSV file. If it is one, open it in your spreadsheet program and save it again. |
| *That is an older Excel file, or one with a password.* | Open it in Excel, choose **Save As**, pick **Excel Workbook (.xlsx)** without a password, and import the new file. |
| *Couldn't reach the book lookup service.* | The computer is offline. Fill in the details by hand. |

## Other problems

| Problem | Why | What to do |
| --- | --- | --- |
| The scanner types nothing | The cursor isn't in the barcode box, or the scanner isn't in keyboard mode. | Click into the barcode box first. Test the scanner in Notepad. |
| The scanner types the number but nothing happens | It doesn't press Enter after the code. | Set the scanner to send Enter (see its manual), or press Enter yourself. |
| A book is on the shelf but shows On loan | It came back without being scanned. | Scan it at **Return**. Waive the fine if it wasn't the member's fault. |
| A member says they returned a book you still show as out | Same as above, or the book really is still with them. | Check the shelf. Check the title's loan history to see when it went out. |
| Fines look wrong after changing the rules | Each loan keeps the rules it was issued with. | This is expected. See [What a rule change affects](04-setting-up.md#what-a-rule-change-affects). Waive and charge by hand if the library decides otherwise. |
| A section is missing from the side menu | Your role can't open it. | Check [Roles and permissions](12-reference.md#roles-and-permissions) and ask an administrator. |
| A renewed membership still shows as expired | Renewing adds to the old expiry date. | Press **Renew membership** again until the expiry date is in the future. |

## Things Khulla can't do yet

So nobody builds a routine around something that doesn't work:

| Not yet possible | Instead |
| --- | --- |
| **Mark copy lost** on the loans list does nothing. | Follow [A borrower lost a book](07-circulation.md#a-borrower-lost-a-book). |
| **Renew automatically when nobody is waiting** saves but does nothing. | Renew loans at the desk. |
| A lost or damaged copy can't be made available again. | Withdraw it and add the book as a new copy with a new label. |
| Copies can't be moved from one title to another. | See [If you created the same title twice](05-catalogue.md#if-you-created-the-same-title-twice). |
| Part payments of a fine. | Collect the fine when it is fully paid. |
| Khulla sends no emails or text messages. | Save **Overdue notices** from Reports and contact members yourself. |
| Membership cards aren't printed. | Write the member's barcode on your own cards. |
| Two computers can't share one catalogue. | Keep one computer as the library's computer. |
| Browser and desktop backups can't be swapped. | Restore a backup on the same kind of installation that made it. |

## Getting help

Open **About** from the account menu. It shows your version number and links to the website, the issue tracker on GitHub, email and WhatsApp.

When you report a problem, include:

1. the version number from **About**
2. how you use Khulla (Windows, browser, Android, Linux)
3. exactly what you did, step by step
4. the message on screen, word for word
5. what you expected to happen

Suggestions for new features are welcome on the same issue tracker.
