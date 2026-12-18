# 精简分支维护与同步

本文记录 `slim-special-kibo-markers` 相对 `main` 的修剪边界，供后续合并上游时使用。精简版从 `main` 的 `559aa1b` 分出，首次修剪提交为 `a683ef6`。此后应以实际分支差异为准，不能仅按这两个提交判断后续改动。

## 保留的行为

- 源码、内建目标和运行包只保留 `SpecialKiboMarkers`；保留其 manifest、locales、profile 及构建所需的宿主、SDK 和公共组件
- 插件自动启用，游戏内不显示使用须知或插件管理外壳
- 游戏内默认 `Insert` 显示或隐藏窗口，可在启动器修改快捷键并在下次启动游戏生效；窗口关闭按钮隐藏界面，`F9` 保留插件扫描功能
- 插件窗口缩放至原大字体版的 70%，并按内容调整尺寸；`scan-compact` 窗口 ID 避免旧版保存的 300px 最小宽度覆盖新布局，升级时窗口位置会重置
- 启动器保留客户端、路径和启动操作，不提供完整设置入口，也不自动更新到上游完整版本
- Windows Actions 构建并验证单插件运行包；构建通过不等于已验证游戏内功能
- 产品名为 `Special Kibo Markers`，启动器、数据目录、启动配置、诊断管道和发行包使用独立名称；产物不做 Windows 数字签名

不要因修剪而删除 Runtime 生命周期、插件 Scope/lease、游戏服务、Profile 校验或手工映射安全约束。插件所用的公共代码不一定位于 `plugins/` 下。

## 分支差异及冲突处理

| 位置 | 精简版约束 | 同步时注意 |
| --- | --- | --- |
| `plugins/` | 仅 `SpecialKiboMarkers` | 上游修改已删除插件时会产生修改/删除冲突；保持删除。上游新增插件可能自动合并，须检查并移除，不要误删目标插件依赖的公共组件 |
| `cmake/CabbirdBuiltinPlugins.cmake` | 只注册目标插件，保留统一打包和预览逻辑 | 合并构建助手或目标插件依赖变更，不恢复其他插件 target；目标插件的新增源文件、库或编译选项须同步 |
| `src/plugin/plugin_enablement.cpp` | `Resolve` 默认选中目标 ID，其他 ID 不作为本版插件启用 | 结合上游依赖解析变更检查；现有依赖解析仍可能启用必需依赖，不能把它当作安全沙箱。目标 manifest 新增插件依赖时先评估单插件约束 |
| `plugins/SpecialKiboMarkers/` | 启动时注册并打开窗口 | 合并插件功能、兼容数据和本地化更新，保留窗口恢复行为；服务调用、生命周期及配置持久化应随上游合同一起更新 |
| `src/ui/platform_host.cpp` | 不显示使用须知或管理外壳 | 合并生命周期和资源修复，避免恢复须知或管理界面 |
| `src/render/dx11/embedded_renderer.cpp`、`src/ui/host_ui_service.cpp` | 可配置快捷键切换全局隐藏状态；窗口关闭改为隐藏，窗口自动适应内容 | 保留输入捕获、渲染及窗口生命周期修复，并确认隐藏后能重新打开 |
| `apps/launcher/main.cpp` | 只露出启动流程；不自动检查更新 | 同步启动、客户端识别和错误处理修复，避免恢复设置入口或上游自动更新 |
| `.github/workflows/windows.yml` | 检查 i18n、Profile、唯一插件目录及 DLL，上传运行包 | 保留检查，同时合并工具链和工作流修复；标签 `v*` 仍会触发发布流程，打标签前先确认发布目标和权限 |
| 启动器、Core、CMake 安装和发布脚本 | `SpecialKiboMarkers.exe`、`SpecialKiboMarkers/SpecialKiboMarkers.Core.dll` 和独立启动配置 | 保持启动器解析路径、资源安装、插件包、PDB 和发布清单一致；保留原版共用的进程级 Core 互斥，避免向同一游戏进程加载两个宿主 |
| `README.md`、`docs/user-guide/quickstart.md` | 面向精简版 | 按实际行为更新，不恢复完整平台的操作说明 |

单插件打包不保证旧安装目录只有一个插件：现有清理脚本只清理指定退役包，不会清空所有旧插件。使用独立运行目录验证，不要为了同步而删除用户安装目录或其配置。仓库中其他平台文档仍可能描述完整版本。

## 同步步骤

1. 在精简分支检查并保留工作区改动：

   ```sh
   git status --short --branch
   git fetch origin
   git log --oneline HEAD..origin/main
   git diff --stat HEAD...origin/main
   ```

   此处假设 `origin/main` 是要同步的主分支；如实际使用其他远程，先确认并替换。浅克隆缺少共同历史时，先获取所需历史，再比较或合并。

2. 审阅上游提交及其依赖，再合并：

   ```sh
   git switch slim-special-kibo-markers
   git merge origin/main
   ```

   有冲突时用 `git status` 和 `git diff` 逐项处理，不要对整个文件一律选择某一侧：尤其要同时保留上游共享修复和上表中的精简约束。确认已删除插件的修改/删除冲突仍为删除；也检查无冲突自动合入的新插件及其注册。

3. 合并前或完成后检查 `git diff --check`、暂存差异和最终插件目录。按实际改动更新本文的约束及冲突位置。不要改写他人提交或强制推送来隐藏冲突。

## 验证

Windows 本机按仓库预设构建并安装到独立目录：

```powershell
pwsh -NoProfile -File tools/check_plugin_i18n.ps1 -Plugin SpecialKiboMarkers
pwsh -NoProfile -File tools/check_plugin_profiles.ps1 -Plugin SpecialKiboMarkers
cmake --preset windows-vs2022
cmake --build --preset windows-relwithdebinfo
cmake --install .build/windows-vs2022 --config RelWithDebInfo --prefix .build/windows-vs2022/game-package --component GameRuntime
```

检查新运行包的 `SpecialKiboMarkers/plugins` 仅含 `SpecialKiboMarkers`，且该目录包含 `plugin.dll`、manifest、locales 和 profile。若安装目录来自旧构建，先另选干净目录，不能依赖旧包清理来证明这一点。

推送代码后检查 GitHub Actions 的 `windows` 构建、单插件检查及 `special-kibo-markers-runtime-windows-x64` 产物；仅 Markdown 改动被工作流的路径过滤忽略。`workflow_dispatch` 手动入口是否可用还取决于 GitHub 默认分支上的工作流配置。

需要实际运行时，在获授权的自有环境检查：启动器选择客户端和路径、插件自动启用、游戏输入与窗口交互、`Insert` 隐藏/恢复、关闭按钮后重新打开、`F9` 扫描与设置保存。实机、Profile 扫描及其他进程操作遵循仓库工具权限约束；未执行时明确记录，不以 CI 成功代替实机结果。
