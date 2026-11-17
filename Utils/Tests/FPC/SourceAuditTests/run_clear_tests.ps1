$ErrorActionPreference = 'Stop'
$repo = (Get-Item -LiteralPath "$PSScriptRoot\..\..\..\..").FullName
$bin = [IO.Directory]::CreateDirectory("$PSScriptRoot\bin").FullName
$fixture = Join-Path $bin ("clear-" + [Guid]::NewGuid().ToString('N'))
$copy = Join-Path $fixture "project with spaces & 'quote' ! (test)"
$outside = Join-Path $fixture 'other project'
$link = Join-Path $copy 'linked folder'
$historyLink = Join-Path $copy '__history\linked folder'
try {
    [void][IO.Directory]::CreateDirectory("$copy\__history")
    [void][IO.Directory]::CreateDirectory($outside)
    Copy-Item -LiteralPath "$repo\clear.bat" -Destination $copy
    [IO.File]::WriteAllText("$copy\a b.map", 'remove')
    [IO.File]::WriteAllText("$copy\__history\old.pas", 'remove')
    [IO.File]::WriteAllText("$copy\keep.pas", 'keep')
    [IO.File]::WriteAllText("$outside\keep.map", 'keep')
    foreach ($directory in '__recovery\nested', 'session.log\nested', '.git', 'nested') {
        [void][IO.Directory]::CreateDirectory((Join-Path $copy $directory))
    }
    foreach ($name in 'nested\a.dcu', 'nested\a.drc', 'nested\a.o', 'nested\a.LOG', '__recovery\nested\old.pas', 'session.log\nested\old.pas', 'hidden.map') {
        [IO.File]::WriteAllText((Join-Path $copy $name), 'remove')
    }
    [IO.File]::SetAttributes("$copy\hidden.map", [IO.FileAttributes]::Hidden)
    [IO.File]::WriteAllText("$copy\.git\keep.map", 'keep')
    [IO.File]::WriteAllText("$copy\nested\keep.pas", 'keep')
    New-Item -ItemType Junction -Path $link -Target $outside | Out-Null
    New-Item -ItemType Junction -Path $historyLink -Target $outside | Out-Null
    Push-Location -LiteralPath $outside
    try {
        & "$copy\clear.bat"
        if ($LASTEXITCODE) { throw "clear exited $LASTEXITCODE" }
    } finally { Pop-Location }
    foreach ($name in "$copy\__history\old.pas", "$copy\a b.map", "$copy\__recovery", "$copy\session.log", "$copy\nested\a.dcu", "$copy\nested\a.drc", "$copy\nested\a.o", "$copy\nested\a.LOG", "$copy\hidden.map") {
        if (Test-Path -LiteralPath $name) { throw "未清理 $name" }
    }
    foreach ($name in "$copy\keep.pas", "$copy\nested\keep.pas", "$copy\.git\keep.map", "$outside\keep.map", $link, $historyLink) {
        if (-not (Test-Path -LiteralPath $name)) { throw "误删 $name" }
    }
    Write-Output 'PASS clear.bat'
} finally {
    if ([IO.Directory]::Exists($historyLink)) { [IO.Directory]::Delete($historyLink, $false) }
    if ([IO.Directory]::Exists($link)) { [IO.Directory]::Delete($link, $false) }
    if ((Test-Path -LiteralPath $fixture) -and
        ((Get-Item -LiteralPath $fixture).Parent.FullName -eq $bin)) {
        Remove-Item -LiteralPath $fixture -Recurse -Force
    }
}
