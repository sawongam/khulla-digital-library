# The circulation desk

Most of the day happens here. **Circulation** has five screens: **Loans**, **Check out**, **Return**, **Reservations** and **Fines**. The two buttons at the top of the dashboard, **Check out a copy** and **Return a copy**, go straight to the desks.

## Checking books out

**Circulation → Check out**

![The check-out desk with one member chosen and one copy added.](../../../docs/screenshots/checkout.png)

1. **Find the member.** Scan or type their barcode, or search by name or phone, and pick them. The member always comes first, because their category decides the loan period and how many books they may take.
2. **Add each book.** Click in **Scan or type a barcode**, then scan each copy (or type the barcode and press Enter). Each one is added to the list. Press the × on a row to take it off.
3. **Check the summary** on the right: how many copies, the member's borrowing limit, the loan period, the date the books are due back, and any fines they already owe.
4. Press **Confirm checkout.**

Either all the books in the list are checked out or none are, so a power cut or a refusal never leaves half a checkout recorded.

To start from a member's page instead, open the member and press **Check out**.

### Printing a slip

After a checkout, press **Print slip** to give the member a list of the books and when each is due. The button stays until you choose the next member. For everything a member has out, open their page and press **Print slip** next to **On loan now**.

The slip prints through your computer's normal print window. On a receipt printer it is only as long as it needs to be. On ordinary paper it prints in the top corner. Set the paper width (58 mm or 80 mm) in the printer's own settings first.

### The due date

The due date is today plus the loan period, counted in calendar days. With a 14-day period, a book borrowed on the 3rd is due on the 17th. Holidays and days the library is closed are not skipped.

### When Khulla refuses

Khulla checks the rules when you add a book and again when you confirm. If something is wrong it tells you why. The usual reasons:

- the member is suspended, archived, or their membership has expired
- the member already has as many books as their category allows
- the member has an overdue book, and your library blocks that
- the member owes more in fines than their category allows
- the copy is already out, or is marked lost or damaged
- the copy is on the hold shelf for someone else, or another member reserved this title first
- the title is reference only (not lendable), or has been archived

What to do about each one is in [Messages at the desk](11-troubleshooting.md#messages-at-the-desk).

## Taking books back

**Circulation → Return**

1. Scan each book coming back. Khulla finds its loan and shows who had it, how many days late it is, and the fine, before anything is saved.
2. Choose the **Condition** of the books: New, Good, Fair or Poor. It is recorded for every book in this return, so return books in different condition separately.
3. If the library is at fault for the lateness (a day you were unexpectedly closed, for example), tick **Waive the fines on this return**. The waiver is recorded under your name.
4. Check the summary (copies returning, late copies, fines due) and press **Confirm return.**

For each book, Khulla then:

- closes the loan
- raises an overdue fine on the member's record if the book was late (unless you waived it)
- sets the book aside for the next person waiting if someone reserved the title, and shows it as Reserved. Otherwise the book becomes Available again.

> [!TIP]
> Take the book back even if the member can't pay the fine today. The fine stays on their record. Holding the book behind the desk keeps the loan open and makes every count wrong.

You can also return a single book from the **Loans** list or from the member's page with **Return copy**.

## Renewing a loan

**Circulation → Loans**, then **Renew loan** in the menu on the loan's row.

A renewal moves the due date forward from the current due date, not from today. Renewing early loses nothing: a book due on the 17th, renewed on the 10th with a 14-day period, is now due on the 31st. A book that is already late may still be late after renewing, and the days it was late before still count toward its fine.

The renewal period is the category's **Renewal period** if it has one, otherwise its loan period.

Khulla won't renew when:

- the loan has already been renewed as many times as the rules allow
- another member is waiting for this title (they come first; ask for the book back)
- the book has already been returned

## The loans list

**Circulation → Loans** shows every book that is out. Across the top are counts for **On loan**, **Due back today**, **Overdue** and **Holds waiting**, and filters for the same.

![The loans list.](../../../docs/screenshots/loans.png)

Each row shows the title, member, barcode, date issued, due date, status and fine. On an overdue loan, the fine is what the member would owe if the book came back today. It is only recorded when the book is actually returned.

**Export CSV** saves the list, as currently filtered, as a spreadsheet file with one row per book. It includes the member's barcode, email, phone and whether they agreed to notices, so you can use it to send reminders from your own email program.

The menu on each row has **Return copy**, **Renew loan** and **Open member**. It also shows **Mark copy lost**, which does nothing yet. For a lost book, follow the steps below.

### A borrower lost a book

1. Take the book back at **Circulation → Return** as if it had been returned. This closes the loan. Tick **Waive the fines on this return** if you don't want to charge for lateness as well.
2. Go to **Catalogue → Copies**, find the copy, and choose **Mark as lost**.
3. Open the member's page and press **Charge a fine** (in the Fines section). Choose the reason **Lost copy** and enter the amount. The title's replacement cost is a good guide.

A damaged book works the same way, with **Mark as damaged** and the reason **Damaged copy**.

## Reservations (holds)

**Circulation → Reservations**

A hold is a member's place in the queue for a title whose copies are all out. It is for the title, not for one particular copy: whichever copy comes back first goes to the first person waiting.

### Placing a hold

Press **Place a hold**, choose the member and the title, and confirm. Khulla refuses if:

- the member is suspended, archived or expired
- the member already has as many holds as their category allows (3 by default)
- the title is archived or reference only
- the member already has a hold on that title

### How the queue works

1. Holds are served in the order they were placed. The **Queue** column shows each member's position: #1, #2 and so on.
2. When a copy of the title comes back at the return desk, Khulla gives it to the first person waiting. Their hold becomes **Ready for pickup** and the copy becomes **Reserved**. Put the book on your hold shelf.
3. Let the member know their book is ready. Khulla doesn't send messages, so phone them or tell them in person.
4. The member has the number of **Hold shelf days** (7 by default) to collect it. The **Expires** column shows the last day.
5. When they come, check the book out to them as usual. Their hold closes as **Collected**.
6. If they don't come in time, the hold closes as **Expired** and the copy goes to the next person waiting, or back to Available if nobody else is waiting. Khulla does this by itself.

If a copy of the title is already on the shelf (someone found it, or it was returned without being scanned), use **Mark ready for pickup** to set it aside for the first person waiting.

**Cancel hold** takes a member out of the queue.

A hold doesn't recall a book that is already out. It stops that loan from being renewed, and claims the book when it comes back.

| Hold status | Meaning |
| --- | --- |
| Waiting | In the queue. No copy set aside yet. |
| Ready for pickup | A copy is on the hold shelf for this member. |
| Collected | The member borrowed it. |
| Expired | Not collected in time. |
| Cancelled | Cancelled by staff. |

## Fines

**Circulation → Fines**

Across the top: the total **Outstanding**, what was **Collected this month**, what was **Waived this month**, and how many **Members owing**. The list shows the member, the reason, the title, when it was raised, the amount and the status (Unpaid, Paid or Waived).

If your library has turned fines off, this screen isn't shown. See [Loan rules](04-setting-up.md#fines).

### How an overdue fine is worked out

Khulla only records an overdue fine when the book is returned. Until then, the amount you see against a late loan is an estimate of what it would be if it came back today.

1. Count the days between the due date and the return date.
2. Take away the grace days.
3. If nothing is left, there is no fine. Otherwise multiply by the fine per day.
4. If that is more than the maximum fine per copy, charge the maximum instead.

The rates used are the ones the loan was issued with, not today's settings.

With 5 per day, 1 grace day and a maximum of 500:

| Due | Returned | Days late | Days charged | Fine |
| --- | --- | --- | --- | --- |
| 10 March | 10 March | 0 | 0 | 0 |
| 10 March | 11 March | 1 | 0 (grace) | 0 |
| 10 March | 12 March | 2 | 1 | 5 |
| 10 March | 20 March | 10 | 9 | 45 |
| 10 March | 10 June | 92 | 91 | 455 |
| 10 March | 20 June | 102 | 101 | 500 (101 × 5 = 505, so the maximum applies) |

### Settling a fine

- **Collect payment** records the whole fine as paid.
- **Waive fine** cancels it. The waiver is recorded under your name.

Both are available on the Fines screen and on the member's page. Payments can't be split yet: if a member pays part of a fine, note it in the member's notes and collect the fine when it is fully paid.

### Charging a fine by hand

**Charge a fine** is on the member's page, in the Fines section. Use it for a lost or damaged book, or a membership fee. Choose the reason, enter an amount above zero, and add a note if you like.

Don't use it for late books. Khulla raises those when the book comes back, and adding one by hand charges the member twice.
