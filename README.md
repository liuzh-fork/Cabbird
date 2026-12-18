# Special Kibo Markers

本分支只构建和加载 `SpecialKiboMarkers`，提供特殊奇波原生标记和地图扫描

## 使用

下载 GitHub Actions 的 Windows x64 runtime 构建产物并解压，运行 `SpecialKiboMarkers.exe`，选择客户端及游戏路径，然后启动并附加游戏

游戏内插件自动启用，按 **Insert** 显示或隐藏插件窗口（可在启动器修改快捷键），按 **F9** 扫描一次；自动扫描可在插件窗口中设置。窗口显示时不强制释放游戏鼠标；需要操作窗口时先通过游戏界面显示鼠标；快捷键修改在下次启动游戏后生效

程序使用独立的 `SpecialKiboMarkers` 数据目录和 `SpecialKiboMarkers.json` 启动配置，不会覆盖原版的配置；不支持与原版同时加载到同一游戏进程。精简版不会加载其他插件，也不会自动更新到上游完整版本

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

同步 `main` 时参见[精简分支维护与同步](docs/developer-guide/slim-branch-maintenance.md)

本项目采用 [AGPL-3.0-only](LICENSE)，第三方许可见 [NOTICE](NOTICE)
