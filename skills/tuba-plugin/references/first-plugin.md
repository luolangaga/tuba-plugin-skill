# 第一次做插件，从想法到发布

下文是 AI 的分步参考。每次只展开用户当前需要的一步。命令里的路径由 AI 换成本机真实路径，优先替用户执行。用户已经有项目时，先保留原项目和包身份。

## 1　电脑准备好了吗

在插件项目目录打开 PowerShell。可以在文件资源管理器打开项目文件夹，在地址栏输入 powershell 并回车。把 $skill 设成实际技能目录，下面以 Codex 默认安装位置为例。

```powershell
$skill = Join-Path $HOME '.codex\skills\tuba-plugin'
& "$skill\scripts\check-environment.ps1"
```

看到「SDK 已就绪」说明已找到编译工具。SDK 负责把代码变成程序，只有 Runtime 只能运行程序。插件使用的 TubaWinUi3.PluginSdk 是另一份依赖，构建时由 NuGet 下载，无需单独安装 Visual Studio。

- 没有 SDK 时，先说明安装内容，再问「要我用 Windows 自带的软件安装工具帮你装 .NET 10 SDK，还是你想自己点官网下载？」用户选安装后执行下面两种方式之一。出现系统授权或协议提示时让用户阅读决定。
- 没有 WinGet 时，打开 Microsoft Store，搜索并安装或更新「应用安装程序」，关闭终端后重开。也可打开 [微软 .NET 10 下载页](https://dotnet.microsoft.com/download/dotnet/10.0)，选择 SDK 下的 Windows 安装程序。在「设置 → 系统 → 系统信息 → 系统类型」查看 x64 或 ARM64。
- 如果本机限制运行脚本，改用下方单条命令，不要修改系统执行策略。

```powershell
& "$skill\scripts\check-environment.ps1" -InstallSdk
# 或手动运行
winget install --exact --id Microsoft.DotNet.SDK.10 --source winget
```

重新打开终端，运行 `dotnet --list-sdks`，找到以 10.0. 开头的正式版本。再运行 `dotnet --version` 检查项目所用版本。找不到命令时先检查 PATH 和终端是否重开。报告缺少特定版本时检查上级目录 global.json，保留其他项目正在用的 SDK。参见[微软 Windows 安装说明](https://learn.microsoft.com/zh-cn/dotnet/core/install/windows)。

## 2　先做一个能用的版本

确认想解决的问题、输入和结果后，在新目录复制 assets/HelloPlugin。名称示例「照片整理助手」，包 ID 示例 Tubatools.YourName.PhotoHelper。向用户解释显示名称可以改，包 ID 像更新用的固定地址。使用用户自己的名字和功能名替换示例。不要直接上传示例。

问用户「你希望别人在哪个分类找到它？希望打开后先看到什么？」把页面控制在一项核心任务。照示例实现操作、成功提示和失败提示，删除未使用的操作。第一次打包前核对 [API 和清单说明](plugin-api.md)。

## 3　打包并在本机试用

在只有一个项目的目录运行下面的命令。工具箱 AI 工作区请将输出改为工作区根目录的 artifacts 顶层，宿主只扫描该层本轮产生的包。

```powershell
dotnet restore
dotnet pack -c Release -o ./artifacts
Get-ChildItem ./artifacts/*.nupkg
```

.nupkg 就是待安装的插件压缩包。把下面的文件名换成刚生成的那一份，确认 ID、版本、清单、入口 DLL 和图标。基础结构检查不会运行代码，也不能证明实际功能正常。

```powershell
& "$skill\scripts\check-package.ps1" -Package ./artifacts/Tubatools.YourName.PhotoHelper.1.0.0.nupkg
```

- NU1301 通常需要检查联网和 NuGet 源。运行 `dotnet nuget list source`，核对是否启用了 https://api.nuget.org/v3/index.json 。不要清空用户现有源。NU1101 则核对包名、版本和启用的源。
- 使用工具箱 AI 工作区时，等本轮加载完成，在「内置工具」搜索工具名，打开并试一次真实输入。再试空输入、关闭重开和停用。独立项目目录不会被自动扫描。没有开发宿主时说明已完成的验证，帮助用户进入工具箱 AI 开发工作区重新打包试用，不能承诺双击 nupkg 就可以安装。
- 问「第一次打开会不会不知道点哪里？结果和你想的一样吗？」优先修正影响使用的问题，确认后再谈分享。

## 4　上传到 NuGet，让其他人搜到

先问是否愿意公开。上传后别人可以下载包里的程序和资源。只想自己用就停在本地交付，给出包路径。分享给朋友时解释普通插件商店只搜索公开源，开发环境才能使用本地加载流程。

1. 确认包名可用。打开 https://www.nuget.org/packages/ 加上实际 PackageId，已有别人持有的同名包就换名字。网页未找到也不能保证名字可用。检查 csproj 的 Authors、Description、Version 和 PackageTags。标签须含 Tubatools，选择如 1.0.0 的稳定版本。核对清单中的 name、description 和 author。变更后重新打包。
2. 和用户一起过一遍将公开的内容，排除密钥、账号、私人路径和无权发布的素材。提供包所在文件夹和精确文件名，分清历史版本。说明取消列出也无法收回别人已经下载的副本。
3. 打开 [NuGet 上传页](https://www.nuget.org/packages/manage/upload)。首次使用时让用户自行登录微软账号，按提示关联或创建 NuGet 账户、确认邮箱并完成验证。不要索要密码、验证码或 API Key。无法登录时先停在这一步。
4. 在上传页选择刚才检查过的 .nupkg，等待解析。核对 ID、版本、作者、许可证、说明、标签和所有者。发现不对就返回修改项目并重新打包。确认是否公开这一份，用户同意后由用户点击提交按钮。不要重复提交。
5. 上传完成后查看包页面和验证状态。等待验证和搜索索引完成。将实际包页面链接交给用户。工具箱里打开「内置工具 → 插件」，搜索包 ID，选择安装，阅读权限提示后确认。MSIX 和便携版分别安装。请对方试一次主要功能并确认版本。
6. 搜不到时先看 NuGet 页面是否验证成功、是否列出、是否稳定版、是否有 Tubatools 标签。上传报版本冲突时保留同一 PackageId，把版本从 1.0.0 增到 1.0.1，重新打包并检查。更新后重启工具箱核对版本。更多细节见 [NuGet 发布说明](https://learn.microsoft.com/nuget/nuget-org/publish-a-package)。

交付时分别写明环境检查、本机试用、公开上传和商店安装的实际状态。没有上传就直说「包已保存在本机，还没有公开」。
