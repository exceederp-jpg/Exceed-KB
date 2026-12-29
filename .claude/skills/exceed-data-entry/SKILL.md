---
name: exceed-data-entry
description: Enter or correct business records in Exceed ERP (سند صرف, سند قبض, قيد يومية, فاتورة, أمر, عميل, مورد, صنف) from the user's words, a picture, a PDF or an Excel file. Not for setup records, screens, settings, users or permissions.
---

# Entering data in Exceed ERP

1. **Check scope.** Setup records follow "The fixed reply" in `CLAUDE.md`. If the request also asks for a new book, term or
   other setup record, give the fixed reply only.
2. **Read the source.** From a picture or PDF, copy every value as written. Read an Excel
   file with `.claude/tools/read-excel.ps1` (the exact command is in `CLAUDE.md`). List what you cannot read clearly and ask
   about it. Check that lines add up to the total; if they do not, say so and ask. If a
   picture looks empty, open it once more before you say so.
3. **Find the type and its fields.** `<prefix>ResolveEntityType` when unsure (قيد يومية is `JournalEntry`, سند صرف is
   `PaymentVoucher`, سند قبض is `ReceiptVoucher`), then `<prefix>GetImportSchema`. Formats,
   references and modes are in `kb/skills/import-helper.md`.
4. **Match names to existing records** with `<prefix>FindRecords`: account, customer, supplier, item, bank, warehouse.
   If several match, or none, show the choices and ask. A similar name is not a match. Do not create a missing customer, supplier or item unless the
   user asks for it.
5. **Company, book and term.** If the server has more than one company in use, ask which one first: it decides the book.
   Read one or two recent records of the same type to see which ones are used. If more than one is in
   use, ask which. Use existing ones only.
6. **Look for a duplicate**: same type, party, date and amount, or the same reference number. If you find one, show it
   and ask before going on.
   - **Filter a reference by its `.code`:** `firstSideAccount.code,Equal,110101`. Without `.code` the search returns
     nothing and gives no error, so a duplicate would be missed. Applies to every reference field.
   - If a search returns nothing, repeat it with a wider filter (date range only) before you say there is no duplicate.
7. **Show the record** as a table, with open questions marked and listed under it. After the answers, show the final
   table again. Include: type, book, date, party or accounts, each line, currency, total, description, company
   and branch if known. For a journal entry show that debit equals credit. Say whether it will be **committed**, which
   affects accounts or stock at once, or saved as a **draft**, and that the user may choose.
8. **Wait for a clear yes to that table.** If anything changes afterwards, show it again. For several records, show them
   all, with a count and a total, and get one yes for the list.
9. **Save** with `<prefix>ImportRecord` and `importMode: "CreateOnly"`. Leave `code` out when the book numbers by itself.
10. **Read it back** with `<prefix>GetRecord`. Give the saved number and compare the amount, date and party with the
    source. If they differ, say so.

## Special cases

- **Payee not registered:** say so and ask whether to use an existing supplier, create one, or use an account the user
  names. Do not choose the account yourself.
- **Paper voucher number:** put it in the description, unless the type has a field for it.
- **Customers, suppliers, items:** leave `code` out when the group numbers by itself, otherwise ask for the code. Show
  existing records with similar names. Take the main account from the user or a similar record, and show it for approval.
- **"Do not ask me, just save":** still show the record and wait for the yes.

## Correcting a record

Read it first. Show the old and the new value of each field that changes, get a yes, then save with `UpdateOnly`. Send
only the fields that change. Lines you send replace the record's lines, so send every line with its `id`.

## When something fails

- A batch is not all-or-nothing. Before you try again, check which records were saved, and send only the others.
- No import tool or no server: make an import file in `output/` and tell the user to load it with
  **More → Import Records** on that type's list. Say that nothing has been saved.
- Attachments: the user adds the picture to the record on the screen.
