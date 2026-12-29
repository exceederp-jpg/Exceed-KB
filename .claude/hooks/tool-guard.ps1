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

# Shell: reading commands only. Scripts and programs are refused, because they could reach the server directly.
$shell = 'Only reading commands run here: grep, rg, cat, head, tail, ls, wc, sort, uniq, cut, tr, echo, cd, pwd, git status, git log, git pull, and the two scripts in .claude/tools (see CLAUDE.md). Use the Write tool for files in output/. Do not look for another way to run a script or call the server.'
function Test-ReadCommand($cmd) {
  $cmd = $cmd.Trim()
  # the two scripts of this folder, with one quoted path and simple options
  if ($cmd -cmatch '^powershell -NoProfile -ExecutionPolicy Bypass -File \.claude/tools/(read-excel|check-json)\.ps1 ("[^"$`\r\n]+"|''[^''\r\n]+'')( -Sheet ("[^"$`\r\n]+"|''[^''\r\n]+''))?( -MaxRows \d+)?$') { return $true }
  $x = $cmd -replace "'[^']*'", 'Q'
  if ($x -match '[`]|\$\(|\$\{|<\(|\\\r?\n|/dev/(tcp|udp)') { return $false }
  $x = $x -replace '"(\\.|[^"\\])*"', 'Q'
  $x = $x -replace '\\.', 'Q' -replace '2>\s*/dev/null|2>&1', ''
  if ($x -match '[<>"''(){}]') { return $false }
  foreach ($part in ($x -split '[;|&\r\n]+')) {
    $p = $part.Trim(); if (-not $p) { continue }
    if ($p -cmatch '^git (status|log|pull)( -[A-Za-z0-9-]+)*$') { continue }
    if ($p -cnotmatch '^(grep|rg|cat|head|tail|ls|wc|sort|uniq|cut|tr|echo|cd|pwd)(\s|$)') { return $false }
    if ($p -match '^(rg|sort)\b' -and $cmd -match '--?(pre|hostname-bin|compress-program|output)|\s-\w*o|\s-\w*z') { return $false }
  }
  return $true
}

try {
  [Console]::InputEncoding = New-Object System.Text.UTF8Encoding $false
  [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
  $call = [Console]::In.ReadToEnd().Trim([char]0xFEFF, ' ', "`r", "`n", "`t") | ConvertFrom-Json
  $name = [string]$call.tool_name
  if (-not $name) { throw 'no tool name' }

  if ($name -match '^(Bash|PowerShell|Monitor)$') {
    if ($name -eq 'Bash' -and (Test-ReadCommand ([string]$call.tool_input.command))) { exit 0 }
    Answer 'deny' $shell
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
  if ($tool -match '(?i)Import|Term|Config|Create|Insert|Update|Delete|Edit|Put|Upload|Discussion|WebApp|HtmlWidget|Kill|Evict|Regenerate|Reload|Refresh|erpDocs|Docs$|^browser_|^computer|^navigate|^app_|terminal|shell|exec|request|fetch|http') { Answer 'deny' $blocked }
  Answer 'ask' 'This tool is not one of the known report and dashboard tools. Allow it only if it is a report of yours.'
} catch {
  [Console]::Error.WriteLine('The tool check failed, so the call was blocked.')
  exit 2
}
