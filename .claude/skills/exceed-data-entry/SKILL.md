---
name: exceed-data-entry
description: Enter or correct business records in Exceed ERP (سند صرف, سند قبض, قيد يومية, فاتورة, أمر, عميل, مورد, صنف) from the user's words, a picture, a PDF or an Excel file. Not for setup records, screens, settings, users or permissions.
---

# Entering data in Exceed ERP

1. **Check scope.** Setup records follow "The fixed reply" in `CLAUDE.md`.
2. **Read the source.** From a picture or PDF, copy every value as written. List what you cannot read clearly and ask
   about it. Check that lines add up to the total; if they do not, say so and ask.
3. **Find the type and its fields.** `<prefix>ResolveEntityType` when unsure, then `<prefix>GetImportSchema`. Formats,
   references and modes are in `kb/skills/import-helper.md`.
4. **Match names to existing records** with `<prefix>FindRecords`: account, customer, supplier, item, bank, warehouse.
   If several match, or none, show the choices and ask. Do not create a missing customer, supplier or item unless the
   user asks for it.
5. **Book and term.** Read one or two recent records of the same type to see which ones are used. If more than one is in
   use, ask which. Use existing ones only.
6. **Look for a duplicate**: same type, party, date and amount, or the same reference number. If you find one, show it
   and ask before going on.
7. **Show the record** as a table: type, book, date, party or accounts, each line, currency, total, description, company
   and branch if known. For a journal entry show that debit equals credit. Say whether it will be **committed**, which
   affects accounts or stock at once, or saved as a **draft**, and that the user may choose.
8. **Wait for a clear yes to that table.** If anything changes afterwards, show it again. For several records, show them
   all, with a count and a total, and get one yes for the list.
9. **Save** with `<prefix>ImportRecord` and `importMode: "CreateOnly"`. Leave `code` out when the book numbers by itself.
10. **Read it back** with `<prefix>GetRecord`. Give the saved number and compare the amount, date and party with the
    source. If they differ, say so.

## Correcting a record

Read it first. Show the old and the new value of each field that changes, get a yes, then save with `UpdateOnly`. Send
only the fields that change. Lines you send replace the record's lines, so send every line with its `id`.

## When something fails

- A batch is not all-or-nothing. Before you try again, check which records were saved, and send only the others.
- No import tool or no server: make an import file in `output/` and tell the user to load it with
  **More → Import Records** on that type's list. Say that nothing has been saved.
- Attachments: the user adds the picture to the record on the screen.
