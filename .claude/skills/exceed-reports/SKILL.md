---
name: exceed-reports
description: Build, fix or restyle an Exceed ERP report or printing form (تقرير, نموذج طباعة) - Report Wizard, Printing Form Wizard, Jasper .jrxml, Virtual Entity, report SQL and parameters, wrong figures in a report, report designs, summary cards. Not for changes to screens, documents or system settings.
---

# Exceed ERP reports

1. Check scope first. If the request needs anything other than a report, follow "The fixed reply" in `CLAUDE.md`.
2. Read `kb/skills/report-writer.md` and follow it. For the run-time designs or summary cards of a hand-written
   `.jrxml`, also read `kb/skills/report-design.md`.
3. Prefer the Report Wizard when it can do the job: the user can maintain it without code.
4. Find tables and columns in `kb/data-model/`. Do not guess a column name.

## Delivery

- **New report, import tool connected:** show the user the code, names and group, get a yes, then save a
  `ReportDefinition` with `<prefix>ImportRecord` as the guide says.
- **New report, no server:** save the `.jrxml` in `output/`. The user loads it on **Administration → Reports → Report
  Definition**, field **Report File**. For a wizard report, give the wizard's fields and rows as a table to fill in.
- **Existing report, report tools connected:** read it with `<prefix>GetReportQuery`. Show the change, get a yes, then use
  `<prefix>UpdateReportQuery` or `<prefix>UpdateReportContent`. Keep the `previousSql` that comes back, to undo.
- **Test** with `<prefix>RunReport` on a short date range when it is available. If not, say the report has not been run.

## Check these before you deliver

- **Repeated totals.** A header amount joined to its lines repeats once per line. Sum the line's `netValue`, or read
  the header alone. If a query joins two grids of one document, total each grid in its own subquery first. `DISTINCT`
  is not a fix: it drops real rows that happen to be equal.
- **What the figure includes.** Tell the user whether returns are subtracted, whether tax is included, and which
  documents are counted.
- **Several currencies.** Document amounts may be in the document's currency. If the user has more than one, say
  that the total may mix them and ask how they want it shown.
- **Who sees which rows.** A hand-written report shows every branch and company to anyone who can run it, unless it
  has a `SECURITY_CONSTRAINTS` parameter: "Limiting what each user sees" in
  `kb/docs/platform/reports/reports-guide.md`. Mention this and offer to add it.
- **Arabic screen names.** Take them from the Arabic page in `kb/docs/ar/`; do not translate them yourself.
