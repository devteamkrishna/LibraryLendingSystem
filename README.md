# Library / Equipment Lending System (Business Central AL)

A small, self-contained Business Central extension that manages checking out and
returning books and equipment. Built as a portfolio sample: complete enough to
demonstrate real AL patterns (tables, relations, enums, business logic
codeunits, page actions, permission sets, demo data), small enough to read in
one sitting.

## What it does

- **Lending Item** — the catalog (books, equipment, electronics, furniture),
  tracking Total vs. Available Quantity.
- **Borrower** — the people who can check items out; can be blocked.
- **Loan** — the transaction record. Status flows `Active → Returned`,
  `Active → Overdue`, or `Active → Lost`.
- **Lending Management** codeunit — `ReturnItem`, `MarkOverdue`, `MarkLost`,
  and `RefreshOverdueStatuses` (batch-marks any active loan past its due date
  + grace period as Overdue).
- Checking an item out is just **creating a Loan record** — the table's
  `OnInsert` trigger validates the item/borrower (not blocked, copies
  available), defaults the due date from Setup, and decrements Available
  Quantity. This means the same logic runs whether a loan is created from the
  UI or from code (e.g. the demo data installer), with no duplication.

## Design notes worth calling out

- **No unnecessary No. Series.** Loan entries use a plain `AutoIncrement`
  integer key instead of a No. Series, because nothing about them needs
  gap-free, human-meaningful numbering — this sidesteps an entire class of
  "number already exists" bugs.
- **Demo data installer is atomic.** All demo records are created inside a
  single `[TryFunction]` call. If any step fails, every change made inside
  that call is automatically rolled back — so a failed install never leaves
  half the data behind.
- **Demo data installer is idempotent.** Every entity is checked
  ("does this code already exist?") before being inserted, and running the
  installer a second time just reports "already installed" instead of
  erroring or duplicating rows.
- **No User/Guid lookups.** The app deliberately doesn't tie anything to the
  current Business Central user, avoiding a common pitfall where
  `Get(UserId())` fails because the `User` table's primary key is a `Guid`,
  not the username text.

## Try it

1. Publish the extension.
2. Open **Lending Setup**, click **Install Demo Data**.
3. Open **Loans** — you'll see one of each status (Active, Overdue, Returned,
   Lost), so every workflow action has something to click on immediately.
4. Open **Lending Items** — see Available Quantity change as you check things
   out and return them.

## Object ID range

50200–50249 (chosen to sit outside Microsoft's reserved ranges and typical
AppSource partner ranges — replace with your own registered range before any
real deployment).
