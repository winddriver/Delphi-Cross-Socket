@echo off
setlocal DisableDelayedExpansion
set "CLEAR_ROOT=%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command ^
 "& {" ^
 "$ErrorActionPreference = 'Stop';" ^
 "$root = (Get-Item -LiteralPath $env:CLEAR_ROOT).FullName;" ^
 "$prefix = $root.TrimEnd('\') + '\';" ^
 "$extensions = '.dcu', '.drc', '.map', '.o', '.log';" ^
 "function Clear-BuildFiles([string]$Directory, [bool]$EntireDirectory) {" ^
 "    foreach ($item in Get-ChildItem -LiteralPath $Directory -Force) {" ^
 "        if (-not $item.FullName.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {" ^
 "            throw ('Directory outside cleanup root: ' + $item.FullName);" ^
 "        };" ^
 "        if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $item.Name -eq '.git') {" ^
 "            continue;" ^
 "        };" ^
 "        if ($item.PSIsContainer) {" ^
 "            $remove = $EntireDirectory -or $item.Name -in '__history', '__recovery' -or $item.Name -like '*.log';" ^
 "            Clear-BuildFiles $item.FullName $remove;" ^
 "            if ($remove -and -not (Get-ChildItem -LiteralPath $item.FullName -Force | Select-Object -First 1)) {" ^
 "                [IO.Directory]::Delete($item.FullName, $false);" ^
 "            };" ^
 "        } elseif ($EntireDirectory -or $item.Extension -in $extensions) {" ^
 "            Remove-Item -LiteralPath $item.FullName -Force;" ^
 "        };" ^
 "    };" ^
 "};" ^
 "Clear-BuildFiles $root $false;" ^
 "}"
exit /b %errorlevel%
