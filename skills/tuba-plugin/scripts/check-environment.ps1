[CmdletBinding()]
param([switch]$InstallSdk)
$ErrorActionPreference = 'Stop'
function Find-DotNet10Sdk {
    $paths = @((Get-Command dotnet.exe -ErrorAction SilentlyContinue).Source, "$env:ProgramFiles\dotnet\dotnet.exe")
    foreach ($path in $paths) {
        if ($path -and (Test-Path -LiteralPath $path)) {
            $found = @(& $path --list-sdks | Where-Object { $_ -match '^10\.0\.\d+\s' })
            if ($found.Count) {
                Write-Host "SDK 已就绪 $($found[-1])"
                return $path
            }
        }
    }
}
$winget = Get-Command winget.exe -ErrorAction SilentlyContinue
if ($winget) { Write-Host "WinGet $(& winget.exe --version)" }
$exe = Find-DotNet10Sdk
if (!$exe) {
    if (!$InstallSdk) {
        Write-Warning '未找到 .NET 10 SDK 正式版。只检查了环境，未安装软件。征得用户同意后可加 -InstallSdk。'
        if (!$winget) { Write-Warning '未找到 WinGet。请先安装应用安装程序或从微软官网下载 .NET 10 SDK。' }
        exit 2
    }
    if (!$winget) { throw '请在 Microsoft Store 安装或更新「应用安装程序」，重新打开终端后重试。' }
    & winget.exe install --exact --id Microsoft.DotNet.SDK.10 --source winget
    if ($LASTEXITCODE -ne 0) { throw "WinGet 安装未完成，退出码 $LASTEXITCODE。检查上方提示。" }
    $exe = Find-DotNet10Sdk
    if (!$exe) { throw '请重新打开终端，再运行环境检查。' }
}
Write-Host "dotnet 路径 $exe"
$selected = & $exe --version
if ($LASTEXITCODE -ne 0) { throw '检查当前目录及上级目录的 global.json。' }
Write-Host "当前目录实际选择的 SDK $selected"
if ($selected -notmatch '^10\.') { Write-Warning '当前目录选用了其他 SDK。先尝试构建，检查 global.json，勿卸载其他 SDK。' }
& $exe nuget list source
if ($LASTEXITCODE -ne 0) { throw '无法列出 NuGet 源，请检查 NuGet.Config。' }
