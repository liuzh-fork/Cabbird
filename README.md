# DamageReplay

本分支只构建和加载 DamageReplay，用于按配置重放本地玩家伤害

## 使用

下载 GitHub Actions 的 Windows x64 runtime 构建产物并解压，运行 `DamageReplay.exe`，选择客户端及游戏路径，然后启动并附加游戏

游戏内插件默认关闭，打开插件窗口后启用并设置每次伤害的重放次数；可通过插件窗口配置启用快捷键

程序使用独立的 `DamageReplay` 数据目录和 `DamageReplay.json` 启动配置，不会覆盖原版的配置；不支持与原版同时加载到同一游戏进程。运行包只包含 DamageReplay 插件

构建产物不包含 Windows 数字签名。升级此前的精简版时，新目录不会自动迁移旧配置

本工具并非游戏官方产品，使用风险自负，请遵守游戏用户协议。日志和诊断数据可能包含敏感信息，分享前请审查

## 构建

需要 Windows x64、Visual Studio 2022 C++ 工具链、Windows SDK 和 CMake：

```powershell
cmake --preset windows-vs2022
cmake --build --preset windows-relwithdebinfo
cmake --install .build/windows-vs2022 --config RelWithDebInfo --prefix .build/windows-vs2022/game-package --component GameRuntime
```

`.github/workflows/windows.yml` 在 GitHub Actions 构建并上传 runtime 产物。其余开发与 API 文档描述的是完整平台，部分界面和插件不适用于本分支

本项目采用 [AGPL-3.0-only](LICENSE)，第三方许可见 [NOTICE](NOTICE)
