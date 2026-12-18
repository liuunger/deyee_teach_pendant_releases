# Deyee 示教器发布包（deyee_teach_pendant_releases）

> 本仓存放构建好的双平台交付包（**解压目录，不含 zip**），不放源码。
> 源码、构建脚本与开发说明见主仓 `deyee_teach_pendant`。
> 仓库为私有，需授权访问。

## 版本列表

| 版本 | 平台 | 交付目录 | 源提交 |
|------|------|----------|--------|
| [2026-12-17.2](releases/2026-12-17.2/) | Linux x86_64（单版本，按 Ubuntu 分 22.04 / 24.04 两个变体） | `releases/2026-12-17.2/ubuntu22.04-x64/` · `ubuntu24.04-x64/` | `9fd7daf3`（master） |
| [2026-12-17](releases/2026-12-17/) | Linux x86_64 | `releases/2026-12-17/` | `020748a2`（master） |
| [2026-12-08.3](releases/2026-12-08.3/) | Windows x64 + Linux x86_64 | `releases/2026-12-08.3/` | `40a0c5e5`（master） |

> **构建环境备注**：`2026-12-17.2` 提供两个 Ubuntu 适配变体（同一源提交 `9fd7daf3`，仅构建环境不同）：
> `ubuntu22.04-x64`（glibc 2.35 / libfmt8 / OpenCV 4.5d，2026-12-18 重编）与
> `ubuntu24.04-x64`（glibc 2.38 / libfmt9 / OpenCV 4.6，2026-12-17 构建）。请按本机 Ubuntu 版本选择。
> `2026-12-17` 的 Linux 二进制仍为 Ubuntu 24.04 构建，Ubuntu 22.04 上请使用 `2026-12-17.2/ubuntu22.04-x64` 或 `2026-12-08.3`。

## 快速开始

### Windows x64

1. 进入 `releases/2026-12-08.3/windows-x64/`；
2. **真机联调前**：把官方 `OpenNI2.dll` 与 `OpenNI2/Drivers/orbbec.dll`
   放到 `app/`（第三方运行时不在发布包内，缺少时 exe 无法启动）；
3. 真机：双击 `run.bat`；只想查看界面：双击 `run-ui-only.bat`
   （会自动放入 OpenNI2 空实现，相机不可用）。

### Linux x86_64

按本机 Ubuntu 版本选择变体目录：

```bash
# Ubuntu 22.04
cd releases/2026-12-17.2/ubuntu22.04-x64 && ./run.sh
# Ubuntu 24.04
cd releases/2026-12-17.2/ubuntu24.04-x64 && ./run.sh
```

单一版本不区分 deyee / bit：自动探测相对 exe 的 `deyee_vision_system/` 与 `bit_vision_system/`；
状态栏显示当前「服务端地址」，点「选择视觉目录…」切换并持久化到 `config/vision_root.json`。
点「选择…」可切换视觉根目录（保存到 `config/vision_root.json`，当前页立即生效、其余页面重启生效）。

Linux 版的 Qt / OpenCV / fmt 使用系统依赖，包内已带 OpenNI2；
系统依赖清单见 [docs/DEPLOY-LINUX.md](docs/DEPLOY-LINUX.md)。

## 相机配置

- `2026-12-17.2`：单版本；自动探测 `deyee_vision_system` / `bit_vision_system` 或由状态栏选择目录
  （`config/vision_root.json`）；包内配置占位 `app/deyee_vision_system/config/vision_setting.json`。
- `2026-12-17`：包内视觉配置位于 `app/bit_vision_system/config/vision_setting.json`；
  程序默认视觉根目录已切换为 `bit_vision_system`。
- `2026-12-08.3`：包内 `deyee_vision_system/config/vision_setting.json` 已包含
  `orbbec_gemini_305` / `orbbec_gemini_336L`。

## 版本记录

见 [CHANGELOG.md](CHANGELOG.md)。

## 说明

- 交付内容由主仓 `deyee_teach_pendant` 构建，以解压目录形式存放，不提供 zip；
  版本目录下的 `BUILD-INFO.txt` 记录对应源提交与构建时间。
- 版本目录内另有 `README-FIRST.txt`、`DEPLOY-LINUX.md`、`DEPLOY-WINDOWS.md`。
- 仅用于配套硬件，不构成通用软件分发。
- 修改本仓内文件不会影响源码；问题与需求请回主仓反馈。
- 平台部署细节：
  [docs/DEPLOY-WINDOWS.md](docs/DEPLOY-WINDOWS.md) ·
  [docs/DEPLOY-LINUX.md](docs/DEPLOY-LINUX.md)
