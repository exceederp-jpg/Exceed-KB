# PreToolUse: block tools that change the system or fetch documentation from outside this folder.
# Report and dashboard tools pass. Saving a business record asks the user; saving a setup record is blocked.
# An unknown tool asks the user. If the check itself fails, the call is blocked.
function Answer($decision, $reason) {
  @{ hookSpecificOutput = @{ hookEventName = 'PreToolUse'; permissionDecision = $decision; permissionDecisionReason = $reason } } | ConvertTo-Json -Compress
  exit 0
}
$blocked = 'Not available here: this assistant covers data entry, reports, dashboards and reading figures only. Give the fixed reply from CLAUDE.md if the user asked for this.'

# Only the types listed in savable-types.txt may be saved. A type that is not listed is refused.
function Test-DataType($type) {
  $list = [IO.File]::ReadAllLines((Join-Path $PSScriptRoot 'savable-types.txt'))
  return $list -ccontains $type
}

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
  if ($tool -match '(?i)GetImportSchema$') {
    if (Test-DataType ([string]$call.tool_input.entityType)) { exit 0 }
    Answer 'deny' $blocked
  }
  if ($tool -match '(?i)ImportRecord$') {
    $records = $call.tool_input.recordsJson
    if ($records -is [string]) { $records = $records | ConvertFrom-Json }
    $types = @($records.PSObject.Properties | ForEach-Object { $_.Name })
    if ($types.Count -eq 0) { throw 'no records' }
    foreach ($t in $types) { if (-not (Test-DataType $t)) { Answer 'deny' "$blocked Refused type: $t" } }
    if (@('CreateOnly', 'UpdateOnly') -cnotcontains [string]$call.tool_input.importMode) { Answer 'deny' 'Use importMode CreateOnly to add or UpdateOnly to correct, so that no record is overwritten by mistake.' }
    Answer 'ask' ("Save on the server ($($call.tool_input.importMode)): " + ($types -join ', ') + '. Allow only if you have checked the record shown in the chat.')
  }
  if ($tool -match '(?i)Import|Term|Config|Create|Insert|Update|Delete|Edit|Put|Upload|Discussion|WebApp|HtmlWidget|Kill|Evict|Regenerate|Reload|Refresh|erpDocs|Docs$|^browser_|^computer|^navigate|^app_') { Answer 'deny' $blocked }
  Answer 'ask' 'This tool is not one of the known report and dashboard tools. Allow it only if it is a report of yours.'
} catch {
  [Console]::Error.WriteLine('The tool check failed, so the call was blocked.')
  exit 2
}
