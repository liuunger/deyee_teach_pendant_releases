# Deyee 示教器发布包（deyee_teach_pendant_releases）

> 本仓只存放**构建好的双平台交付包**，不放源码。
> 源码、构建脚本与开发说明见主仓 `deyee_teach_pendant`。

## 版本列表

| 版本 | 平台 | 交付包 |
|------|------|--------|
| [2026-12-08.3](releases/2026-12-08.3/) | Windows x64 + Linux x86_64 | `deyee_teach_pendant_20261208.zip` |
| [2026-12-08.2](releases/2026-12-08.2/) | Windows x64 + Linux x86_64 | `deyee_teach_pendant_20261208.zip` |
| [2026-12-08](releases/2026-12-08/) | Windows x64 + Linux x86_64 | `deyee_teach_pendant_20261208.zip` |
| [2026-11-19](releases/2026-11-19/) | Windows x64 + Linux x86_64 | `deyee_teach_pendant_20261119.zip` |

## 快速开始

### Windows x64

1. 下载并解压 `releases/<版本>/deyee_teach_pendant_<日期>.zip`；
2. 进入 `windows-x64/`；
3. **真机联调前**：把官方 `OpenNI2.dll` 与 `OpenNI2/Drivers/orbbec.dll`
   放到 `app/`（第三方运行时不在发布包内，缺少时 exe 无法启动）；
4. 真机：双击 `run.bat`；只想查看界面：双击 `run-ui-only.bat`
   （会自动放入 OpenNI2 空实现，相机不可用）。

### Linux x86_64

```bash
cd linux-x64
./run.sh
```

Linux 版的 Qt / OpenCV / fmt 使用系统依赖，包内已带 OpenNI2；
系统依赖清单见 [docs/DEPLOY-LINUX.md](docs/DEPLOY-LINUX.md)。

## 校验

在 `releases/<版本>/` 目录下执行：

```bash
sha256sum -c SHA256SUMS
```

## 版本记录

见 [CHANGELOG.md](CHANGELOG.md)。

## 说明

- 交付包由主仓 `deyee_teach_pendant` 构建；
  每个版本目录下的 `BUILD-INFO.txt` 记录了对应的源提交与构建时间。
- 仅用于配套硬件，不构成通用软件分发。
- 修改本仓内文件不会影响源码；问题与需求请回主仓反馈。
- 平台部署细节：
  [docs/DEPLOY-WINDOWS.md](docs/DEPLOY-WINDOWS.md) ·
  [docs/DEPLOY-LINUX.md](docs/DEPLOY-LINUX.md)
