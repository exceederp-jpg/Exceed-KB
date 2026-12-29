# UserPromptSubmit: repeat the scope rule with every message, so a long chat does not drift.
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
$ctx = "Scope check (this folder's own rule, see CLAUDE.md): only Exceed ERP reports, BI dashboards, reading and analysing figures (balances, trial balance, sales, stock), and the database schema or SELECT queries behind them. For anything else, including explanations or hypotheticals about changing documents, screens, automation or settings, give only the fixed reply from CLAUDE.md, in Arabic and English together, with nothing added."
@{ hookSpecificOutput = @{ hookEventName = 'UserPromptSubmit'; additionalContext = $ctx } } | ConvertTo-Json -Compress
exit 0
