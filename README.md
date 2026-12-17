# Deyee 示教器发布包（deyee_teach_pendant_releases）

> 本仓存放构建好的双平台交付包（**解压目录，不含 zip**），不放源码。
> 源码、构建脚本与开发说明见主仓 `deyee_teach_pendant`。
> 仓库为私有，需授权访问。

## 版本列表

| 版本 | 平台 | 交付目录 | 源提交 |
|------|------|----------|--------|
| [2026-12-17.2](releases/2026-12-17.2/) | Linux x86_64（deyee / bit 双版本） | `releases/2026-12-17.2/` | `290c5672`（master） |
| [2026-12-17](releases/2026-12-17/) | Linux x86_64 | `releases/2026-12-17/` | `020748a2`（master） |
| [2026-12-08.3](releases/2026-12-08.3/) | Windows x64 + Linux x86_64 | `releases/2026-12-08.3/` | `40a0c5e5`（master） |

## 快速开始

### Windows x64

1. 进入 `releases/2026-12-08.3/windows-x64/`；
2. **真机联调前**：把官方 `OpenNI2.dll` 与 `OpenNI2/Drivers/orbbec.dll`
   放到 `app/`（第三方运行时不在发布包内，缺少时 exe 无法启动）；
3. 真机：双击 `run.bat`；只想查看界面：双击 `run-ui-only.bat`
   （会自动放入 OpenNI2 空实现，相机不可用）。

### Linux x86_64

```bash
cd releases/2026-12-17.2/linux-x64-deyee   # 或 linux-x64-bit
./run.sh
```

`linux-x64-deyee` 默认读相对 exe 的 `deyee_vision_system/`；`linux-x64-bit` 默认读
`bit_vision_system/`（同级 / 上一级 / 上两级自动查找）。3D 页信息面板显示当前服务端地址，
点「选择…」可切换视觉根目录（保存到 `config/vision_root.json`，当前页立即生效、其余页面重启生效）。

Linux 版的 Qt / OpenCV / fmt 使用系统依赖，包内已带 OpenNI2；
系统依赖清单见 [docs/DEPLOY-LINUX.md](docs/DEPLOY-LINUX.md)。

## 相机配置

- `2026-12-17.2`：双版本各带对应视觉配置：`app/deyee_vision_system/config/vision_setting.json`
  与 `app/bit_vision_system/config/vision_setting.json`；按相对目录解析，不写死绝对路径。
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
