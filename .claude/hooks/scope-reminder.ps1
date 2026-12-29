# UserPromptSubmit: repeat the scope rule with every message, so a long chat does not drift.
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
$ctx = "Scope check (this folder's own rule, see CLAUDE.md): only Exceed ERP data entry (business records, saved only after the user says yes to the exact record shown), reports, BI dashboards, reading and analysing figures (balances, trial balance, sales, stock), and the database schema or SELECT queries behind them. For anything else, including technical support and explanations or hypotheticals about changing the document cycle, screens, automation or settings, give only the fixed reply from CLAUDE.md, in Arabic and English together, adding only what CLAUDE.md allows."
@{ hookSpecificOutput = @{ hookEventName = 'UserPromptSubmit'; additionalContext = $ctx } } | ConvertTo-Json -Compress
exit 0
