# Print the rows of an .xlsx file as tab-separated text. Reads only; needs no Excel. Windows PowerShell 5.1.
param([Parameter(Mandatory = $true)][string]$Path, [string]$Sheet = '', [int]$MaxRows = 500)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
Add-Type -AssemblyName System.IO.Compression.FileSystem
if ([IO.Path]::GetExtension($Path) -notin '.xlsx', '.xlsm') { throw 'Only .xlsx and .xlsm files. Ask the user to save the file as .xlsx.' }
$zip = [IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $Path).ProviderPath)
try {
  function Read-Part($name) {
    $e = $zip.GetEntry($name); if (-not $e) { return $null }
    $x = New-Object Xml.XmlDocument; $x.XmlResolver = $null
    $r = New-Object IO.StreamReader($e.Open(), [Text.Encoding]::UTF8)
    try { $x.LoadXml($r.ReadToEnd()) } finally { $r.Close() }
    return $x
  }
  $shared = @(); $ss = Read-Part 'xl/sharedStrings.xml'
  if ($ss) { $shared = @(foreach ($si in $ss.GetElementsByTagName('si')) { (@($si.GetElementsByTagName('t') | Where-Object { $_.ParentNode.LocalName -ne 'rPh' } | ForEach-Object { $_.InnerText }) -join '') }) }
  # which cell styles are dates
  $dateStyle = @{}; $st = Read-Part 'xl/styles.xml'
  if ($st) {
    $custom = @{}; foreach ($n in $st.GetElementsByTagName('numFmt')) { $custom[[int]$n.numFmtId] = $n.formatCode }
    $xfs = $st.GetElementsByTagName('cellXfs')[0]; $i = 0
    if ($xfs) { foreach ($xf in $xfs.ChildNodes) {
      $id = [int]$xf.numFmtId; $code = ([string]$custom[$id]) -replace '"[^"]*"|\[[^\]]*\]|\\.', ''
      if (($id -ge 14 -and $id -le 22) -or $code -match '[dmyh]') { $dateStyle[$i] = $true }; $i++ } }
  }
  $wb = Read-Part 'xl/workbook.xml'; $rels = Read-Part 'xl/_rels/workbook.xml.rels'
  $base = [datetime]'1899-12-30'; $pr = $wb.GetElementsByTagName('workbookPr')[0]
  if ($pr -and $pr.date1904 -in '1', 'true') { $base = [datetime]'1904-01-01' }
  $inv = [Globalization.CultureInfo]::InvariantCulture
  foreach ($s in $wb.GetElementsByTagName('sheet')) {
    if ($Sheet -and $s.name -ne $Sheet) { continue }
    $rid = $s.GetAttribute('id', 'http://schemas.openxmlformats.org/officeDocument/2006/relationships')
    $target = ($rels.GetElementsByTagName('Relationship') | Where-Object { $_.Id -eq $rid }).Target
    $target = if ($target.StartsWith('/')) { $target.TrimStart('/') } else { "xl/$target" }
    $x = Read-Part $target; if (-not $x) { continue }
    $rows = $x.GetElementsByTagName('row'); "## sheet: $($s.name) ($($rows.Count) rows)"
    $count = 0
    foreach ($row in $rows) {
      if (++$count -gt $MaxRows) { "... stopped after $MaxRows rows; run again with -MaxRows for more"; break }
      $cells = @{}; $max = 0; $pos = 0
      foreach ($c in $row.GetElementsByTagName('c')) {
        $pos++; if ($c.r) { $pos = 0; foreach ($ch in ($c.r -replace '\d', '').ToCharArray()) { $pos = $pos * 26 + [int]$ch - 64 } }
        $vn = $c.GetElementsByTagName('v')[0]; $v = if ($vn) { $vn.InnerText } else { '' }
        if ($c.t -eq 's' -and $v -ne '') { $v = $shared[[int]$v] }
        elseif ($c.t -eq 'inlineStr') { $v = @($c.GetElementsByTagName('t') | ForEach-Object { $_.InnerText }) -join '' }
        elseif ($c.t -eq 'b') { $v = if ($v -eq '1') { 'TRUE' } else { 'FALSE' } }
        elseif (-not $c.t -or $c.t -eq 'n') {
          if ($v -ne '' -and $c.s -and $dateStyle[[int]$c.s]) { $d = $base.AddDays([double]::Parse($v, $inv)); $v = if ($d.TimeOfDay.Ticks) { $d.ToString('yyyy-MM-dd HH:mm', $inv) } else { $d.ToString('yyyy-MM-dd', $inv) } }
        }
        $cells[$pos] = ($v -replace '[\t\r\n]+', ' '); if ($pos -gt $max) { $max = $pos }
      }
      "$($row.r)`t" + ((1..[Math]::Max(1, $max) | ForEach-Object { $cells[$_] }) -join "`t")
    }
  }
} finally { $zip.Dispose() }
