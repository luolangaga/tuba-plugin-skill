# 图吧工具箱 CE 插件开发技能

将 [skills/tuba-plugin](skills/tuba-plugin) 整个目录复制到 ~/.codex/skills/ 下，保留其中的 assets、agents 和 references。重启 Codex 后，用 `$tuba-plugin 帮我做一个带配置页的文件统计插件` 试用。

技能包含 .NET 10 示例、SDK 2.3.0 接口说明、打包检查和小组件交互指南。示例与开发文档改编自 [图吧工具箱 CE](https://github.com/luolangaga/tubatools)，沿用 GPL-3.0 许可。请勿直接发布示例包名。

## 第一次做插件

直接说「用 $tuba-plugin 带我做第一个插件，我不会写代码」。AI 会分轮了解需求、检查环境、帮你打包，再问你是否要公开。也可以自己阅读[从零开始到上传](skills/tuba-plugin/references/first-plugin.md)。环境检查默认不安装软件，打包检查不会上传文件。
