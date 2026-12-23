# Backups

**Settings → Backup and restore** (administrators only)

Your library's records live in one file on this computer, and nobody else has a copy. If the computer is stolen, breaks, or gets a virus, the records are gone unless you have a backup somewhere else. Everything else in Khulla can be fixed later; a lost catalogue can't.

At the top, the screen shows when the **Last backup** was made, the **Database size**, and where the catalogue file is stored on this computer (**Catalogue stored at**).

## Making a backup

Press **Export** under **Export a backup** and choose where to save the file. It contains everything: titles, copies, members, loans, fines, staff accounts and settings. The file is named with the date and time, for example `khulla-backup-20261221-1730.sqlite`.

A backup that stays on the same computer doesn't protect you from theft, fire or a dead disk. Copy each backup to at least one other place:

- a pen drive or external disk that goes home with someone, or is kept in another room
- another computer, or a cloud drive such as Google Drive

### How often

| Your library | Back up at least |
| --- | --- |
| Lends books every day | Every day, at closing time |
| Open a few days a week | Every week |
| Quiet | Every month, and before any big change |

Also back up before restoring a backup, before erasing the library, and before updating Khulla.

A simple routine: keep the last 7 daily backups, the last 4 weekly ones, and one for each month. The files are small, so keeping old ones costs almost nothing.

> [!TIP]
> Put "Export the backup and take the pen drive" on the closing checklist and give it to a named person. Khulla doesn't remind you.

## Restoring a backup

Press **Choose a file** under **Restore from a backup**, confirm, and pick the backup file.

> [!IMPORTANT]
> Restoring replaces everything in this library with the contents of the file. Anything entered since that backup was made is lost. Export a backup of the current state first, even if you think it is useless. It is your only way to undo.

Khulla checks the file before using it. If it isn't a Khulla backup, is damaged, or was made by a newer version of Khulla, it is refused and your current records are left untouched. Update Khulla first if it says the backup is from a newer version.

When the restore finishes, Khulla restarts. Sign in with an account from the backup.

Use restore to:

- recover after the computer failed or was replaced
- move the library to a new computer (see below)
- undo a serious mistake, such as a large number of records deleted by accident

Backups made by the desktop or phone app and backups made in a web browser use different file types. Restore a backup on the same kind of installation that made it.

## Check and repair records

**Check records** looks for copies whose status doesn't match the loans on record (for example, a copy that shows as available while a loan for it is still open) and corrects them. It changes nothing else, and it never touches copies marked lost or damaged. Use it if a message tells you to, or if a book's status looks wrong.

## Erasing the library

**Erase this library** deletes every title, copy, member and loan on this computer. You have to type your password to confirm. There is no undo; only a backup can bring the records back.

Use it only when giving the computer away, or to start again from nothing.

## Moving to a new computer

1. On the old computer, export a backup and copy it to a pen drive.
2. Check that the file is on the pen drive and isn't empty (0 bytes).
3. Install Khulla on the new computer and open it.
4. On the first setup screen, choose **Restore from a backup instead**, confirm, and pick the file.
5. Khulla restarts. Sign in with your usual account; staff accounts and passwords come across in the backup.
6. Set the theme, colour and language again under **Settings → Appearance**. They belong to the computer, so they aren't in the backup.
7. Check a few members, a few titles and the loan rules.
8. Only then stop using the old computer.

## Updating Khulla

Open the account menu and choose **Check for updates**. What happens next depends on how you installed Khulla:

| Installed from | How it updates |
| --- | --- |
| Windows installer | Press **Download update**, then **Restart and update**. Khulla backs up your catalogue, closes, installs the new version and opens again. |
| Microsoft Store | The Store updates it. **Open Microsoft Store** to check. |
| Google Play | Play updates it. **Open Google Play** to check. |
| Windows portable zip, Linux, or the Android APK | Khulla tells you a new version exists and opens the download page. Install the new version over the old one; your records are stored separately and carry over. |
| Web browser | Press **Reload now**. |

With **Check automatically** on, Khulla asks once a day whether a new version exists. Nothing about your library is sent.

> [!WARNING]
> **Microsoft Store version:** when you uninstall it, Windows deletes its data, and that data is your catalogue. Export a backup and copy it somewhere else before you uninstall, reset the app, or switch to the installer version. The installer and the portable zip keep the catalogue when removed.

## Using Khulla in a browser

In a web browser, the records are stored inside that browser on that computer. Another browser, another computer, or a private window sees a different, empty library. Clearing the browser's site data deletes the library.

Browsers can also delete stored data by themselves when the computer runs short of space, or (in Safari) after some days without a visit. If the Backup page shows **This browser may clear the catalogue**, press **Keep the catalogue** to ask the browser to keep it. If the browser says no, installing the web app or bookmarking the page often helps.

For a library's real, everyday records, use the desktop app. If you do use the browser, export backups even more often.

## Trying Khulla with sample data

The `demo-data` folder in Khulla's source code has a ready-made sample library: `khulla-demo.sqlite` for the desktop and phone apps, `khulla-demo.json` for the browser. Finish setup with any details, then restore the sample file. Don't do this on a computer that already holds your real library, because restoring replaces everything.
