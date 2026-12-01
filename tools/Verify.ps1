param([switch]$Integration)
$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '..')
try {
    dotnet build EduConnect.Mvc.csproj --configuration Release
    if ($LASTEXITCODE -ne 0) { throw 'Build không thành công.' }
    $testArguments = @('test', 'tests/MT1/MT1.csproj', '--configuration', 'Release', '--logger', 'trx', '--results-directory', 'artifacts/tests')
    if ($Integration) {
        if (!$env:EDU_TEST_CONNECTION -or $env:EDU_TEST_CONNECTION -notmatch 'Database=EduConnect_Verification_') {
            throw 'Đặt EDU_TEST_CONNECTION tới database kiểm thử trước khi chạy tích hợp.'
        }
    }
    else { $testArguments += @('--filter', 'Category!=Integration') }
    & dotnet @testArguments
    if ($LASTEXITCODE -ne 0) { throw 'Có ca kiểm thử không đạt.' }
    dotnet run --project tests/InputContracts/InputContracts.csproj --configuration Release
    if ($LASTEXITCODE -ne 0) { throw 'Kiểm tra đầu vào không đạt.' }
    foreach ($file in Get-ChildItem -LiteralPath 'wwwroot/js' -Filter '*.js') {
        node --check $file.FullName
        if ($LASTEXITCODE -ne 0) { throw "JavaScript không hợp lệ: $($file.Name)" }
    }
}
finally { Pop-Location }
