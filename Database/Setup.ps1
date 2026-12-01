param(
    [string]$Server = 'localhost',
    [ValidatePattern('^[A-Za-z][A-Za-z0-9_]{0,127}$')]
    [string]$Database = 'KLTN_Full_V2'
)
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '00_EduConnect_Full.sql'
$temporaryScript = [IO.Path]::GetTempFileName()
try {
    $sql = [IO.File]::ReadAllText($source).Replace('KLTN_Full_V2', $Database)
    [IO.File]::WriteAllText($temporaryScript, $sql, [Text.UTF8Encoding]::new($false))
    & (Join-Path $PSScriptRoot '..\tools\Invoke-SqlUtf8.ps1') -Server $Server -Database master -Script $temporaryScript
    Write-Host "Database $Database đã được tạo."
}
finally { Remove-Item -LiteralPath $temporaryScript -ErrorAction SilentlyContinue }
