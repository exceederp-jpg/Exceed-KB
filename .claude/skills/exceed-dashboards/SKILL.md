---
name: exceed-dashboards
description: Build, fix or review an Exceed ERP BI dashboard (داشبورد, لوحة معلومات, لوحة رسوم بيانية, KPI cards, charts, widgets, cross filters, drill-down). Not for changes to screens, documents or system settings.
---

# Exceed ERP dashboards

1. Check scope first. If the request needs anything other than a dashboard, follow "The fixed reply" in `CLAUDE.md`.
2. Read `kb/skills/dashboard-designer.md` and follow it. It says which page in `kb/docs/platform/bi/` covers what.
   Those pages are long: list the headings and read only the sections you need.
3. Find tables and columns in `kb/data-model/`. Do not guess a column name.

## Delivery

- **Server connected, with the import tool:** preview, show the user what will be saved, get a yes, then save with
  `<prefix>ImportRecord`, in the order the guide gives. Send `chartConfigJSON` as a JSON string.
- **Otherwise** deliver **one import file** in `output/`, keyed `BICrossFilter`, `DashBoardWidgetWizard`, `DashBoardWidget`,
  `DashBoard`, in that order. The user loads it with **More → Import Records** on the DashBoard list.
- When the dashboard tools are available, use
  `<prefix>PreviewDashboardWidget`, `<prefix>RunDashboardWidget` and `<prefix>RunDashboard` to check the figures.
- Check with `.claude/tools/check-json.ps1` that the file is valid JSON before you hand it over. If nothing was previewed on a server, say so.
