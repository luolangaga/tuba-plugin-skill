---
name: tuba-plugin
description: 从零陪新手制作图吧工具箱 CE 插件，分轮提问，检查 Windows 开发环境、用 WinGet 安装 .NET SDK、写代码、排错、打包、教用户上传 NuGet 和更新。适用于 TubaWinUi3.PluginSdk、tubatools.json、插件 XAML 页面、工具注册、启动钩子、插件图标、NuGet 包结构与安装问题。用户询问桌面小组件扩展时也可用来确认宿主和插件的能力边界。
---

# 图吧工具箱插件开发

## 先聊清楚，再做一小步

默认用户第一次写插件。主动提问，按阶段多轮交流，每次只问一两个会影响结果的问题。给两三个通俗选项、推荐理由和自由补充的机会。先听答案再做依赖它的决定。不要一次发整份问卷，也不要重复问已知信息。每轮简短复述新决定，说明接下来能看到什么。用户要求直接做时，用可逆的默认值继续。

- 第一次先问「你希望打开插件后完成什么事？能举一个你平时会遇到的例子吗？」如果已经有目标，追问输入和期望看到的结果。别先问框架、类名和包 ID。
- 需求明确后，用一句话描述操作路径。比如「选文件夹 → 预览重复文件 → 勾选后处理」。问「只看报告，还是还要处理文件？建议先只看报告，可以先核对结果。」按需求追问数据留在本机还是联网、是否记住上次选择。只讨论相关的风险。
- 原型前问偏好，例如「点一下直接出结果，还是打开一个能调参数的页面？」推荐一个，说明取舍。把第一版做成能真实试用的最小功能。
- 试用后先问「从哪里点进去的？实际看到了什么？」出现问题时先看本地日志，缺信息才请对方描述卡住的那一步。再问「下一版最想改哪一处？」不要替用户宣布满意。
- 交付前问「只在自己电脑用、发给朋友，还是让所有人在工具箱里搜到？」选择公开后，再确认显示名称、作者署名、简介和包 ID。展示实际包名、版本与公开范围，得到明确发布意愿后才进入上传步骤。

## 带新手走完流程

先读[新手陪跑手册](references/first-plugin.md)。能自己完成的检查、构建、验证由你操作。每次用户需要动手时只给当前一步、成功标志和失败后的办法，等对方反馈再继续。首次出现术语时解释用途。环境用 [check-environment.ps1](scripts/check-environment.ps1) 只读检查，缺 SDK 且用户同意安装才传 -InstallSdk。打包后执行 [check-package.ps1](scripts/check-package.ps1)，然后解释结果。登录、验证码、账户协议和公开发布决定由用户掌握。

先检查现有 csproj、tubatools.json、插件入口和宿主版本。沿用用户已有的包 ID、工具 ID 和设置键。新建项目时从本技能的 [HelloPlugin](assets/HelloPlugin/HelloPlugin.csproj) 复制源码、清单和 assets 到用户项目，排除 bin、obj。在项目副本内工作。

## 选择实现

- 同一领域的多个操作共用一个工具入口。无界面动作用 ExecuteAsync，有界面优先用 Xaml 和事件绑定。使用 XamlPath 时将文件打进包。Xaml、XamlPath、CreateContent、ExecuteAsync 四选一。
- API v2 的入口实现 ITubaPlugin.Register(IPluginHost)，用 RegisterTool(PluginToolDefinition) 注册工具。插件页需要「打开」时用 RegisterOpen，确保 OpenToolAsync 指向真实的工具 ID。
- 先查 [API 与打包约定](references/plugin-api.md) 再调用服务或修改权限。按需声明 icons 等能力，处理服务缺失。只有确需访问宿主内部对象时才讨论 fullTrust。它使插件依赖宿主实现，不能提供隔离。
- 动画、窄窗口、全屏暂停与卸载清理按[交互和性能指南](references/widgets.md)处理。SDK 2.3.0 没有公开桌面卡片注册接口。如果用户要固定到桌面，明确宿主改动范围，不要虚构 RegisterWidget 或把普通工具页当成桌面卡片。

## 构建与验收

1. 示例面向 .NET 10，使用 TubaWinUi3.PluginSdk 2.3.0。新项目同步修改 PackageId、作者、版本、程序集文件名、清单 assembly、entryType 和图标。删除无关示例操作。保留宿主提供的 SDK 程序集身份，避免将其复制进插件。
2. 在独立项目目录执行 `dotnet pack -c Release -o artifacts`。工具箱 AI 工作区改用工作区根目录的 artifacts 作为输出目录。打开 nupkg 检查根目录 tubatools.json、plugin 下的 DLL 与 deps.json、图标和其他运行依赖。比对清单路径、入口类全名、大小写和 apiVersion 2。
3. 在目标宿主验证加载、打开、实际操作、关闭再打开及停用。修改启动钩子时还要检查重启与解除订阅。区分包构建成功、宿主加载成功和功能验证通过。
4. 交付包路径、测试结果与尚未验证的项目。仅在用户明确要求发布时上传。不要提交令牌、签名密钥、用户配置或构建产物。
