# Say whether a file is valid JSON. Reads only.
param([Parameter(Mandatory = $true)][string]$Path)
Add-Type -AssemblyName System.Web.Extensions
$j = New-Object Web.Script.Serialization.JavaScriptSerializer; $j.MaxJsonLength = [int]::MaxValue; $j.RecursionLimit = 500
try { $null = $j.DeserializeObject([IO.File]::ReadAllText((Resolve-Path -LiteralPath $Path).ProviderPath)); 'valid JSON' } catch { "NOT valid: $($_.Exception.InnerException.Message)"; exit 1 }
