# PreToolUse: block tools that change the system or fetch documentation from outside this folder.
# Report and dashboard tools pass. An unknown tool asks the user. If the check itself fails, the call is blocked.
function Answer($decision, $reason) {
  @{ hookSpecificOutput = @{ hookEventName = 'PreToolUse'; permissionDecision = $decision; permissionDecisionReason = $reason } } | ConvertTo-Json -Compress
  exit 0
}
$blocked = 'Not available here: this assistant covers reports, dashboards and reading figures only. Give the fixed reply from CLAUDE.md if the user asked for this.'
try {
  [Console]::InputEncoding = New-Object System.Text.UTF8Encoding $false
  [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
  $call = [Console]::In.ReadToEnd().Trim([char]0xFEFF, ' ', "`r", "`n", "`t") | ConvertFrom-Json
  $name = [string]$call.tool_name
  if (-not $name) { throw 'no tool name' }

  if ($name -match '^(Bash|PowerShell)$') {
    if ([string]$call.tool_input.command -match '(?i)\b(curl|wget|iwr|irm|Invoke-WebRequest|Invoke-RestMethod|Start-BitsTransfer)\b|git\s+clone|namasoft') { Answer 'deny' $blocked }
    exit 0
  }
  if ($name -notlike 'mcp__*') { exit 0 }

  $tool = ($name -split '__')[-1]
  if ($tool -match '(?i)(GetReportQuery|RunReport|UpdateReportQuery|UpdateReportContent|PreviewDashboardWidget|RunDashboardWidget|RunDashboard|DescribeFields|GetEntitySchema|GetEnumValues|ResolveEntityType|SearchByTranslation|FindRecords|GetRecord|countEntities|countEntitiesCreatedWithinDateRange|runReadOnlySqlQuery)$') {
    $text = $call.tool_input | ConvertTo-Json -Compress -Depth 20
    if ($text -match '(?i)EntityFlow|ScreenModifier|ApprovalDefinition|CriteriaBasedValidator|ConfigEntry|AIToolDefinition|APICredentials|WebApp') { Answer 'deny' $blocked }
    exit 0
  }
  if ($tool -match '(?i)Import|Term|Config|Create|Insert|Update|Delete|Edit|Put|Upload|Discussion|WebApp|HtmlWidget|Kill|Evict|Regenerate|Reload|Refresh|erpDocs|Docs$|^browser_|^computer|^navigate|^app_') { Answer 'deny' $blocked }
  Answer 'ask' 'This tool is not one of the known report and dashboard tools. Allow it only if it is a report of yours.'
} catch {
  [Console]::Error.WriteLine('The tool check failed, so the call was blocked.')
  exit 2
}
