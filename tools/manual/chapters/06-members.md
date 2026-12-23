# Members

![The members list.](../../../docs/screenshots/members.png)

Members are the people who borrow books: students, teachers, the public. They are separate from staff accounts. A member can't sign in to Khulla, and a staff account can't borrow. A librarian who also borrows books needs both.

## Registering a member

**Members → Add a member**

Search for the person first (by phone number is quickest) to make sure they aren't already registered. Someone registered twice gets double the borrowing limit, and their history is split across two records.

| Field | Notes |
| --- | --- |
| Full name | Required. |
| Category | Required. Decides how many books they may borrow, for how long, and their fine rate. New members start in **Public**, so change it for students and teachers. See [Member categories](04-setting-up.md#member-categories). |
| Barcode | Filled in by Khulla when you save, for example `MEM-27`. Write it on the member's card. |
| Expires | Filled in by Khulla when you save: the joining date plus the category's membership length. |
| Class / grade, gender, date of birth, blood group, contact details, municipality, occupation, institution, ID verification, emergency contact, guardian, notes | Optional. An administrator can hide the ones your library doesn't use (see [Member form](04-setting-up.md#member-form)). Guardian is for a child's parent or carer. |
| Send overdue notices | On by default. Turn it off for someone who has asked not to be contacted. |

Press **Save member**.

> [!NOTE]
> Khulla doesn't print membership cards. Write the member's barcode on whatever card your library issues, or print it with another program, so the desk can find the member by scanning or typing it.

## The members list

The list shows each member's name, barcode, category, how many books they have out, what they owe, and when their membership expires.

Filters:

- **With loans**: has at least one book out.
- **Owes fines**: has an unpaid fine.
- **Suspended**
- **Expiring**: membership runs out soon.
- **Inactive**: hasn't borrowed for the last 6 months, 1, 2 or 3 years.
- **Often late**: has returned books late at least a given number of times.
- **Archived**

**Export CSV** saves the list, as currently filtered, as a spreadsheet file.

### Standing

Each member has a standing that decides whether they can borrow today:

| Standing | Meaning |
| --- | --- |
| Active | Can borrow. |
| Expiring soon | Can borrow, but the membership runs out soon. Renew it at their next visit. |
| Expired | Can't borrow or reserve until the membership is renewed. |
| Suspended | Can't borrow or reserve until staff reinstate them. |

Even an active member can be refused at the desk: when they're at their borrowing limit, when they have an overdue book (if your library blocks that), or when they owe more than their category allows. The desk tells you which.

## A member's page

Click a member to open their page. At the top: books on loan, overdue, fines owed, and how many books they have borrowed in total. Below that are their details, the books they have now, their fines, and their loan history.

| Action | What it does |
| --- | --- |
| Check out | Opens the check-out desk with this member already chosen. |
| Return copy | Next to each book they have out. Takes that book back without going to the return desk. |
| Collect payment / Waive fine | Next to each unpaid fine. See [Fines](07-circulation.md#fines). |
| Charge a fine | For a lost or damaged book, or a membership fee. |
| Edit member | Change any detail. |
| Renew membership | Moves the expiry date forward by the category's membership length. |
| Suspend membership | Stops them borrowing and reserving. **Reinstate membership** lifts it. |
| Archive member | Takes them off the active list (see below). |
| Delete member | Removes them for good (see below). |

> [!NOTE]
> **Renew membership** adds the membership length to the current expiry date, not to today. For a membership that ran out more than one term ago, the new date can still be in the past. Check the **Expires** date after renewing, and press **Renew membership** again if it hasn't reached the future yet.

## When a member leaves

**Archive** them. They disappear from the members list and from searches at the desk, but their record and history are kept. If they come back, turn on the **Archived** filter, open their row's menu and choose **Restore member**.

**Delete** is for a record created by mistake, such as a duplicate or a test entry. Khulla won't delete a member who still has books out or unpaid fines; take the books back and settle or waive the fines first. After deleting, their past loans remain in reports as *Former member*. Deleting can't be undone.

## Common questions

**A member lost their card.** Keep their record. Write their existing barcode on a new card. Their record holds their loan history and anything they owe.

**Two members have the same name.** Find them by barcode or phone number instead of by name.

**A member wants to change category,** for example a student who became a teacher. Edit the member and choose the new category. Books they already have out keep the terms they were issued with; new loans use the new category.
