param([Parameter(Mandatory=$true)][string]$Package)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $Package).Path)
function Read-PackageEntry([string]$Name) {
    $entry = $zip.GetEntry($Name)
    if (!$entry -or $entry.Length -gt 1048576) { throw "缺少或过大的元数据文件 $Name" }
    $reader = [IO.StreamReader]::new($entry.Open())
    try { $reader.ReadToEnd() } finally { $reader.Dispose() }
}
try {
    $manifest = (Read-PackageEntry 'tubatools.json') | ConvertFrom-Json
    if ($manifest.apiVersion -ne 2 -or !$manifest.entryType -or !$manifest.assembly) { throw '检查 apiVersion、entryType 和 assembly。' }
    foreach ($path in @($manifest.assembly, $manifest.icon)) {
        if ($path -and (!$zip.GetEntry($path) -or $path -match '(^/|(^|/)\.\.(/|$)|:)')) { throw "包内路径无效 $path" }
    }
    $spec = @($zip.Entries | Where-Object { $_.FullName -match '^[^/]+\.nuspec$' })
    if ($spec.Count -ne 1) { throw '包根目录应有一份 nuspec。' }
    [xml]$xml = Read-PackageEntry $spec[0].FullName
    $meta = $xml.package.metadata
    if (($meta.tags -split '[\s,;]+') -notcontains 'Tubatools') { throw '在 PackageTags 加入 Tubatools 后重新打包。' }
    if ($meta.version -match '-') { Write-Warning '预发布版不会出现在工具箱的稳定版搜索结果中。' }
    if ($meta.id -eq 'Tubatools.Hello') { Write-Warning '这是示例包名，请勿上传。' }
    if ($zip.Entries.FullName -match '(^|/)TubaWinUi3.PluginSdk.dll$') { throw '请移除随包附带的宿主 SDK。' }
    Write-Host "基础结构通过 $($meta.id) $($meta.version) $($manifest.entryType)"
    $zip.Entries.FullName
} finally { $zip.Dispose() }
