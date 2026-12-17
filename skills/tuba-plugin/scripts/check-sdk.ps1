param([Parameter(Mandatory=$true)][string]$Project)
$ErrorActionPreference = 'Stop'
$assets = Join-Path (Split-Path (Resolve-Path -LiteralPath $Project).Path) 'obj/project.assets.json'
if (!(Test-Path -LiteralPath $assets)) { throw '请先在插件目录运行 dotnet restore。' }
$data = Get-Content -Raw -LiteralPath $assets | ConvertFrom-Json
$lib = @($data.libraries.PSObject.Properties | Where-Object { $_.Name -like 'TubaWinUi3.PluginSdk/*' })
if ($lib.Count -ne 1 -or $lib[0].Value.type -ne 'package') {
    throw '请检查项目引用。源码引用或多版本项目需要逐个检查实际的 PluginToolDefinition。'
}
$relative = @($lib[0].Value.files | Where-Object { $_ -match '^lib/net10\.0/TubaWinUi3.PluginSdk.dll$' })
if ($relative.Count -ne 1) { throw '包布局变化，请核对实际编译引用。' }
foreach ($folder in $data.packageFolders.PSObject.Properties.Name) {
    $dll = Join-Path (Join-Path $folder $lib[0].Value.path) $relative[0]
    if (!(Test-Path -LiteralPath $dll)) { continue }
    $stream = [IO.File]::OpenRead($dll)
    try {
        $pe = [System.Reflection.PortableExecutable.PEReader]::new($stream)
        $reader = [System.Reflection.Metadata.PEReaderExtensions]::GetMetadataReader($pe)
        $shortcut = $false
        $widget = $false
        foreach ($handle in $reader.TypeDefinitions) {
            $type = $reader.GetTypeDefinition($handle)
            switch ($reader.GetString($type.Name)) {
                'PluginToolDefinition' {
                    $shortcut = @(foreach ($prop in $type.GetProperties()) { $reader.GetString($reader.GetPropertyDefinition($prop).Name) }) -contains 'ShowOnDashboard'
                }
                'IPluginHost' {
                    $widget = @(foreach ($method in $type.GetMethods()) { $reader.GetString($reader.GetMethodDefinition($method).Name) }) -contains 'RegisterWidget'
                }
            }
        }
        [pscustomobject]@{ Package = $lib[0].Name; ShowOnDashboard = $shortcut; RegisterWidget = $widget }
        return
    } finally { if ($pe) { $pe.Dispose() }; $stream.Dispose() }
}
throw '没有找到可读的插件 SDK，不能判断是否支持该属性。'
