---
name: tuba-plugin
description: 创建、修改、排查、构建或打包图吧工具箱 CE 的 C# 插件。适用于 TubaWinUi3.PluginSdk、tubatools.json、插件 XAML 页面、工具注册、启动钩子、插件图标、NuGet 包结构与安装问题。用户询问桌面小组件扩展时也可用来确认宿主和插件的能力边界。
---

# 图吧工具箱插件开发

先检查现有 csproj、tubatools.json、插件入口和宿主版本。沿用用户已有的包 ID、工具 ID 和设置键。新建项目时从本技能的 [HelloPlugin](assets/HelloPlugin/HelloPlugin.csproj) 复制源码、清单和 assets 到用户项目，排除 bin、obj。在项目副本内工作。

## 选择实现

- 同一领域的多个操作共用一个工具入口。无界面动作用 ExecuteAsync，有界面优先用 Xaml 和事件绑定。使用 XamlPath 时将文件打进包。Xaml、XamlPath、CreateContent、ExecuteAsync 四选一。
- API v2 的入口实现 ITubaPlugin.Register(IPluginHost)，用 RegisterTool(PluginToolDefinition) 注册工具。插件页需要「打开」时用 RegisterOpen，确保 OpenToolAsync 指向真实的工具 ID。
- 先查 [API 与打包约定](references/plugin-api.md) 再调用服务或修改权限。按需声明 icons 等能力，处理服务缺失。只有确需访问宿主内部对象时才讨论 fullTrust。它使插件依赖宿主实现，不能提供隔离。
- 动画、窄窗口、全屏暂停与卸载清理按[交互和性能指南](references/widgets.md)处理。SDK 2.3.0 没有公开桌面卡片注册接口。如果用户要固定到桌面，明确宿主改动范围，不要虚构 RegisterWidget 或把普通工具页当成桌面卡片。

## 构建与验收

1. 示例面向 .NET 10，使用 TubaWinUi3.PluginSdk 2.3.0。新项目同步修改 PackageId、作者、版本、程序集文件名、清单 assembly、entryType 和图标。删除无关示例操作。保留宿主提供的 SDK 程序集身份，避免将其复制进插件。
2. 在项目目录执行 `dotnet pack -c Release -o artifacts`。打开 nupkg 检查根目录 tubatools.json、plugin 下的 DLL 与 deps.json、图标和其他运行依赖。比对清单路径、入口类全名、大小写和 apiVersion 2。
3. 在目标宿主验证加载、打开、实际操作、关闭再打开及停用。修改启动钩子时还要检查重启与解除订阅。区分包构建成功、宿主加载成功和功能验证通过。
4. 交付包路径、测试结果与尚未验证的项目。仅在用户明确要求发布时上传。不要提交令牌、签名密钥、用户配置或构建产物。
