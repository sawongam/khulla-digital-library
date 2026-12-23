# Reference

## Roles and permissions

**Change**: can add, edit and delete. **View**: can only look. **–**: can't open it.

| | Administrator | Librarian | Desk assistant | Read only |
| --- | --- | --- | --- | --- |
| Catalogue | Change | Change | View | View |
| Circulation desk | Change | Change | Change | View |
| Members | Change | Change | Change | View |
| Fines | Change | Change | View | View |
| Reports | Change | Change | – | View |
| Library settings | Change | View | – | – |
| Staff accounts | Change | – | – | – |
| Backups and restores | Change | – | – | – |

- A section a role can't open is hidden from the menu.
- When a role can only look, the buttons that would change something aren't shown.
- Appearance (theme, colour, language) is part of Settings, so only librarians and administrators see it.
- A read-only account sees the loans list and the hold queue, but not the check-out and return desks.

## Loan rule defaults

| Rule | Default | Where it's set |
| --- | --- | --- |
| Loan period | 14 days | Loan rules, or per category |
| Copies per member | 5 | Loan rules, or per category |
| Renewals allowed | 2 | Loan rules, or per category |
| Renewal period | same as loan period | Per category only |
| Fine per day | 5 | Loan rules, or per category |
| Grace days | 1 | Loan rules, or per category |
| Maximum fine per copy | 500 | Loan rules, or per category |
| Maximum fine before blocked | no limit | Per category only |
| Membership length | 12 months | Per category only |
| Holds per member | 3 | Per category only |
| Hold shelf days | 7 | Loan rules only |
| Block members with overdue copies | on | Loan rules only |
| Library charges fines | on | Loan rules only |
| Renew automatically | off (doesn't work yet) | Loan rules only |

Amounts are in the library's currency.

## What a rule change affects

| You change | Books already out | New loans |
| --- | --- | --- |
| Loan period | Keep their due date | Use the new period |
| Fine per day, grace days, maximum fine | Fined with the old figures | Use the new figures |
| Borrowing limit, hold limit | Checked at the next check-out or hold | Use the new limit |
| Membership length | Used at the next renewal | Used for new members |
| Currency | Only changes how amounts look | Same |
| A member's category | Keep their original terms | Use the new category |

## Statuses

| Record | Statuses |
| --- | --- |
| Copy | Available, On loan, Reserved, Lost, Damaged |
| Loan | On loan, Due today, Overdue, Returned |
| Member | Active, Expiring soon, Expired, Suspended |
| Hold | Waiting, Ready for pickup, Collected, Expired, Cancelled |
| Fine | Unpaid, Paid, Waived |
| Fine reason | Overdue copy, Damaged copy, Lost copy, Membership fee |
| Return condition | New, Good, Fair, Poor |
| Staff account | Active, Disabled |

## Where your data is

| What | Where |
| --- | --- |
| The catalogue (desktop and phone) | One file in this computer's application data folder. The exact path is shown under **Settings → Backup and restore → Catalogue stored at**. |
| The catalogue (browser) | Inside that browser, on that computer. |
| Backups | Wherever you saved them. |
| Theme, colour and language | On this computer only. Not part of the catalogue or of backups. |

> [!WARNING]
> Don't move, rename or open the catalogue file with another program while Khulla is running, and don't copy it as a backup. Use **Export** instead, which makes a safe copy even while people are working.

## Glossary

| Word | Meaning |
| --- | --- |
| Archive | Hide a record from the normal lists while keeping it and its history. Can be undone with Restore. |
| Barcode | The number that identifies one copy, member or staff account. Copies' barcodes are printed on stickers and scanned at the desk. |
| Category | The type of membership (Student, Teacher, Public...). It sets the member's loan period, limits and fine rate. |
| Check out | Lend a copy to a member. This opens a loan. |
| Copy | One physical book on the shelf, with its own barcode. |
| CSV | A simple spreadsheet file. It opens in Excel or LibreOffice. Not a backup. |
| Due date | The day a loan should come back: the check-out date plus the loan period, in calendar days. |
| Fine | Money a member owes: raised automatically for a late return, or charged by hand for a lost or damaged book or a membership fee. |
| Format | What kind of item a title is: Book, Journal, and so on. |
| Grace days | Late days that cost nothing. |
| Hold | A member's place in the queue for a title. Also called a reservation. |
| Hold shelf | Where a returned book waits for the member who reserved it. |
| ISBN | The publisher's number for a book, printed on the back cover. |
| Lendable | Whether a title may leave the library. Off for reference books. |
| Loan | One copy lent to one member, from check-out until it is returned. |
| Member | Someone who borrows books. Not the same as a staff account. |
| Recovery code | A one-time code from setup that resets the first administrator's password. |
| Renewal | Extending a loan. It moves the due date forward from the current due date. |
| Replacement cost | What it costs to buy one copy of a title again. |
| Restore | Replace everything in the library with the contents of a backup file. |
| Role | What a staff account may do: Administrator, Librarian, Desk assistant or Read only. |
| Shelf location | Where a title's copies are kept, such as a shelf code or call number. |
| Staff account | A person who signs in and uses Khulla. |
| Suspend | Stop a member from borrowing or reserving without removing them. |
| Title | The work itself. One title can have many copies. |
| Waive | Cancel a fine. Recorded under the name of the person who did it. |
| Withdraw | Take a copy out of stock for good. Its loan history is kept. |
