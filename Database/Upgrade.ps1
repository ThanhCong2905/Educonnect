param(
    [string]$Server = 'localhost',
    [ValidatePattern('^[A-Za-z][A-Za-z0-9_]{0,127}$')]
    [string]$Database = 'KLTN_Full_V2'
)
$ErrorActionPreference = 'Stop'
$source = [IO.File]::ReadAllText((Join-Path $PSScriptRoot '00_EduConnect_Full.sql'))
$begin = $source.IndexOf('-- BEGIN CHUAN_HOA_DU_LIEU', [StringComparison]::Ordinal)
$end = $source.IndexOf('-- END CHUAN_HOA_DU_LIEU', [StringComparison]::Ordinal)
if ($begin -lt 0 -or $end -le $begin) { throw 'Khong tim thay phan chuyen doi trong bo SQL.' }
$backup = @"
SET NOCOUNT ON;
IF OBJECT_ID(N'dbo.HoSoGiaSuPhamVi',N'U') IS NOT NULL THROW 51230,N'Database da duoc chuyen doi.',1;
DECLARE @file nvarchar(4000)=CONVERT(nvarchar(4000),SERVERPROPERTY('InstanceDefaultBackupPath'));
SET @file+=N'\${Database}_BeforeNormalization_'+REPLACE(REPLACE(REPLACE(CONVERT(nvarchar(30),SYSDATETIME(),126),':',''),'-',''),'.','')+N'.bak';
BACKUP DATABASE [$Database] TO DISK=@file WITH COPY_ONLY,CHECKSUM;
RESTORE VERIFYONLY FROM DISK=@file WITH CHECKSUM;
SELECT @file AS BackupFile;
"@
& sqlcmd -S $Server -d $Database -E -C -I -b -f 65001 -Q $backup
if ($LASTEXITCODE -ne 0) { throw 'Chua tao duoc ban sao luu hoac database khong dung phien ban.' }
$temporary = [IO.Path]::GetTempFileName()
try {
    [IO.File]::WriteAllText($temporary, $source.Substring($begin, $end - $begin), [Text.UTF8Encoding]::new($false))
    & (Join-Path $PSScriptRoot '..\tools\Invoke-SqlUtf8.ps1') -Server $Server -Database $Database -Script $temporary
    Write-Host "Da chuyen doi database $Database."
}
finally { Remove-Item -LiteralPath $temporary -ErrorAction SilentlyContinue }
