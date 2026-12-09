# Deyee 示教器发布包（GitHub 镜像）

> 本仓存放构建好的双平台交付包**解压后的文件**（不提供 zip）。
> 源码与构建脚本见主仓 `deyee_teach_pendant`。

## 最新版本：2026-12-08.3

- **Linux x86_64**：`releases/2026-12-08.3/linux-x64/`，启动入口 `run.sh`
- **Windows x64**：`releases/2026-12-08.3/windows-x64/`，启动入口 `run.bat`
  （无官方 OpenNI2.dll 时可先用 `run-ui-only.bat` 只看界面）
- 同目录另有 `README-FIRST.txt`、`DEPLOY-LINUX.md`、`DEPLOY-WINDOWS.md`
- 源提交：`40a0c5e5`（master）
- 相机配置：包内 `deyee_vision_system/config/vision_setting.json` 已包含
  `orbbec_gemini_305` / `orbbec_gemini_336L`

## 版本列表

| 版本 | 平台 | 交付方式 |
|------|------|----------|
| 2026-12-08.3 | Windows x64 + Linux x86_64 | 解压目录（本仓） |
| 2026-11-19 | Windows x64 + Linux x86_64 | 仅元数据（zip 在 Gogs 发布仓） |

## 说明

- 本仓是 Gogs 发布仓的 GitHub 镜像；交付内容以解压目录形式存放，不使用 zip。
- Windows 真机需自行提供官方 `OpenNI2.dll` 与 Astra 驱动。
- 仓库为私有，需授权访问。
