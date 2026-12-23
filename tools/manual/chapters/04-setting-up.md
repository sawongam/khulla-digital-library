# Setting up the library

Do this once, before you add any books or members. Every loan copies its rules (loan period, fine rate and so on) on the day it is issued, so loans made before the rules are right keep the wrong rules.

The order that works:

1. Library profile
2. Loan rules
3. Member categories
4. Staff accounts
5. Appearance (optional)

Library profile and loan rules can only be changed by an administrator. Librarians can read them.

## Library profile

**Settings → Library profile**

| Field | What to enter |
| --- | --- |
| Library name | The name used in the app and on labels. |
| Logo | Optional. Shown at the top of the side menu instead of the Khulla logo. After uploading you can crop it. |
| Email, Phone, Address | The library's contact details. |
| Opening hours | Free text, for example *Sun–Fri 10:00–17:00, Sat closed*. |
| Currency | The currency every fine and fee is shown in. Changing it never converts amounts already recorded. |
| Barcodes | How Khulla numbers new copies, members and staff (see below). |

Press **Save profile**.

### How barcodes are numbered

Khulla gives every copy, member and staff account a barcode. Each has a **prefix** and a **next number**:

| For | Default prefix | First barcodes |
| --- | --- | --- |
| Copies | `KH-` | `KH-1`, `KH-2`, `KH-3`... |
| Members | `MEM-` | `MEM-1`, `MEM-2`... |
| Staff | `STF-` | `STF-1`, `STF-2`... |

Set the prefix before you start if you want something else, for example your library's initials. Changing it later is fine: existing barcodes keep their old prefix, new ones get the new prefix, and both keep scanning.

If your books already carry barcode stickers, you can type those numbers in when adding copies instead. Khulla skips any number that is already taken.

## Loan rules

**Settings → Loan rules**

These are the library's defaults. A member category can change most of them for its own members (see the next section).

### Loan periods

| Setting | Default | What it does |
| --- | --- | --- |
| Loan period (days) | 14 | How long a loan lasts. Counted in calendar days, so holidays and closed days count too. |
| Renewals allowed | 2 | How many times one loan can be renewed. |
| Copies per member | 5 | How many books one member may have out at once. |
| Renew automatically when nobody is waiting | Off | **Does not work yet.** The switch saves, but no loan is renewed automatically. Renew at the desk. |

### Holds

| Setting | Default | What it does |
| --- | --- | --- |
| Hold shelf days | 7 | How long a book waits on the hold shelf for the member who reserved it before it passes to the next person. |

### Fines

| Setting | Default | What it does |
| --- | --- | --- |
| Library charges fines | On | Turn off if your library never fines. Fines then disappear from every screen. |
| Fine per day | 5 | Charged for each late day after the grace days. |
| Maximum fine per copy | 500 | The most one late book can cost, however late it is. |
| Grace days | 1 | Late days that cost nothing. |
| Block members with overdue copies | On | A member holding an overdue book can't borrow more until it comes back. |

Amounts are in your library's currency.

> [!NOTE]
> Turning **Library charges fines** off hides fines; it doesn't stop Khulla from recording overdue charges when late books come back. If you turn the setting on again later, every fine recorded in the meantime appears.

### Member form

Choose which optional fields appear when staff add or edit a member: class or grade, gender, date of birth, blood group, email, phone, address, municipality, occupation, institution, ID verification, emergency contact, guardian, notes and the overdue-notice switch. Hide the ones your library doesn't collect so the form stays short. Name, barcode and category are always shown, and a field that already holds a value is never hidden for that member.

Press **Save rules**.

### What a rule change affects

Changing a rule never rewrites loans already issued. Each loan keeps the loan period, fine rate, grace days and maximum fine it was issued with, so a book that is already out keeps its due date and its fine is worked out with the old rate. New loans use the new rules.

## Member categories

**Members → Manage categories**

A category (Student, Teacher, Public and so on) sets the rules for everyone in it. Khulla starts with five: Student, Teacher, Public, Child and Other. Every member belongs to exactly one category. New members start in Public, so remember to change it when you register a student or teacher.

For each category you can set any of these:

- Loan period (days)
- Copies per member
- Renewals allowed
- Renewal period (days): how far a renewal moves the due date
- Fine per day, Grace days, Maximum fine per copy
- Maximum fine before blocked: a member who owes more than this can't borrow
- Membership length (months): how long a membership lasts before it needs renewing
- Holds per member: how many books one member can reserve at once

**Leave a field blank to use the library default.** Blank doesn't mean zero. Only fill in what is different for this category.

Four of these have no setting on the Loan rules page. Unless a category sets them, Khulla uses these defaults:

| Setting | Default when blank |
| --- | --- |
| Renewal period | Same as the loan period |
| Maximum fine before blocked | No limit |
| Membership length | 12 months |
| Holds per member | 3 |

### Example

The library defaults are 14 days, 5 copies, 5 per day, 1 grace day.

| Category | What you fill in | What its members get |
| --- | --- | --- |
| Student | nothing | 14 days, 5 copies, 5 per day |
| Teacher | Loan period 30, Copies per member 10 | 30 days, 10 copies, 5 per day |
| Public | Copies per member 3, Maximum fine before blocked 200 | 14 days, 3 copies, can't borrow while owing more than 200 |

### Archiving a category

A category you no longer use can be archived. It disappears from the list when adding or editing members, but members already in it keep it and keep its rules. You can restore it later. The last category can't be removed.

## Staff accounts

**Staff → Staff accounts → Add staff** (administrators only)

Enter the person's full name, their email (what they will sign in with), a first password, and their role. Tell them the password and ask them to change it under **Your profile** the first time they sign in.

### The four roles

| Role | What they can do |
| --- | --- |
| Administrator | Everything, including staff accounts, library settings and backups. |
| Librarian | The catalogue, the desk, members, fines and reports. Can read the library settings but not change them. No staff accounts, no backups. |
| Desk assistant | Check out, return, holds and members. Can look up books and see what a member owes, but can't edit the catalogue or waive fines. |
| Read only | Can look at the catalogue, loans, members and reports. Changes nothing. |

Give each person the smallest role that covers their job. You can change it any time. **Staff → Roles** shows the full permission list, and so does [Roles and permissions](12-reference.md#roles-and-permissions). The four roles are fixed; you can't create new ones.

### Managing accounts

From the menu on each row of the staff list:

- **Edit account**: change name, email or role. You can't change your own role.
- **Reset password**: set a new password for someone who forgot theirs.
- **Disable account**: the person can no longer sign in. Everything they did stays recorded under their name. **Enable account** reverses it.

When someone leaves, disable their account rather than reusing it for the next person.

Khulla won't let you disable your own account, and it won't let you disable the last active administrator. Make someone else an administrator first. Having two administrators is a good idea anyway, in case one forgets their password.

## Appearance

**Settings → Appearance** (librarians and administrators)

- **Theme**: System, Light or Dark.
- **Brand color**: the colour of buttons and highlights. Pick one of eight, or mix your own. Status colours such as the red for overdue never change.
- **Language**: English or Nepali.

These choices belong to the computer, not to the library's records: they apply to everyone who signs in on this computer, and they are not included in backups. Desk assistants don't see this page, so a shared desk computer stays the way it was set up.
