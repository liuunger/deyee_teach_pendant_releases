# 变更记录

## 2026-12-17.2

- 变更：合并为**单一版本**，不再区分 deyee / bit 两个构建；`visionRoot()` 自动探测相对 exe
  的 `deyee_vision_system/` 与 `bit_vision_system/`（优先带 `data/` 的真实目录，搜索到上四级）。
- 新增：状态栏显示当前「服务端地址」，并提供「选择视觉目录…」按钮；选择后持久化到
  `config/vision_root.json`（优先存相对 exe 路径），所有页面实时解析立即生效；
  环境变量 `DEYEE_VISION_ROOT` 仍可临时覆盖；未选择且探测不到时状态栏提示「未选择」。
- 打包：Linux 交付目录按构建用 Ubuntu 版本分为两个变体：`ubuntu22.04-x64/` 与
  `ubuntu24.04-x64/`（同一源提交，仅构建环境不同）；运行时 `vision_root.json`
  不进入交付包。
- 交付：`releases/2026-12-17.2/`（源提交见 `BUILD-INFO.txt`，master）。
- Ubuntu 适配（2026-12-18）：原 Linux 二进制为 Ubuntu 24.04 构建（需 glibc 2.38 / libfmt9 / OpenCV 4.6），
  在 Ubuntu 22.04 上无法启动；现用 Ubuntu 22.04（glibc 2.35 / libfmt8 / OpenCV 4.5d）
  基于同一源提交 `9fd7daf3` 重新编译为 `ubuntu22.04-x64/`，原产物保留为 `ubuntu24.04-x64/`。
  `2026-12-17` 版本同为 Ubuntu 24.04 构建、未重编。

## 2026-12-17

- 变更：视觉根目录默认切换为 `bit_vision_system`——`deyee::visionRoot()` 候选目录与
  编译期默认根目录均指向 `bit_vision_system`，所有页面/服务（3D 轨迹、轨迹页、课程树、
  标定、力传感器、配置等）统一跟随；采集抓拍拷贝路径去除写死的 `deyee_vision_system`。
- 打包：发布包内视觉配置目录改为 `app/bit_vision_system/config/vision_setting.json`；
  `tools/build_linux64.sh` / `tools/build_win64.sh` 同步支持。
- 功能更新（相对 2026-12-08.3）：3D 回放区间双把手滑块与区间播放、力矢量全量显示与
  差值着色、数据源下拉合并等（源提交 `40a0c5e5` → `020748a2`）。
- 平台：本版仅提供 Linux x86_64 交付目录（本机未安装 Windows 交叉编译工具链，未重打
  Windows 包）；Windows 版仍见 `2026-12-08.3`。
- 交付：`releases/2026-12-17/`（解压目录；源提交 `020748a2`，master）。

## 2026-12-08.3

- 修复：2026-12-08.2 包内 `vision_setting.json` 是构建时快照（21:24），未包含随后识别的
  Gemini 305 / 336L（视觉仓配置 21:28 更新），导致视觉流页仍显示 305 不可用。
  本版重新打包，附带当前配置：`orbbec_gemini_305` available=true，
  devices = Gemini 305 (CV2856D0008C) + Gemini 336L (CPCA963001HJ)。
- 说明：发布包内相机配置是**构建时快照**。现场相机变化后，可设置环境变量
  `DEYEE_VISION_ROOT=<视觉服务根目录>` 让程序读取实时配置，或重新打包。
- 发布仓整理：中间版本 `2026-12-08`、`2026-12-08.2` 与旧版 `2026-11-19` 的交付包已移除，
  发布仓仅保留 `2026-12-08.3`（最新版）。
- 本版起发布仓只提供**解压目录**，不再提供 zip；GitHub 镜像同结构。
- 交付：`releases/2026-12-08.3/`（解压目录；源提交 `40a0c5e5`，master）。

## 2026-12-08.2

- 修复：发布包内相机下拉读不到 `vision_setting.json`——旧代码按 exe 向上两级拼路径，
  发布包布局是 `<平台>/app/`，导致静默回退到 `vision_bar.ui` 硬编码列表，
  `orbbec_gemini_305` 等型号缺失/不可选。现统一走 `deyee::visionRoot`
  （exe 同级 → 上一级 → 上两级），并记录 `vision_root` 日志便于现场排查。
- 功能与 2026-12-08 版相同（3D 实时末端/力显示等），本版仅此修复。
- 包：`releases/2026-12-08.2/`（源提交 `40a0c5e5`，master）。
- 已知限制：同 2026-12-08（两平台未真机冒烟；Windows 需官方 `OpenNI2.dll`；
  `gemini_305` 在线使用需视觉服务实际枚举到该相机；3D/轨迹页仍可按数据口径选择离线型号）。

## 2026-12-08

- 新增：3D 轨迹页实时末端与力显示——白色球 + RGB 三轴、整段历史尾迹（可清空）、
  外部力六维面板（SensorExternal，N/Nm）；遥测断开 ≤1 s 降级、原始坐标模式自动隐藏。
- 新增：3D 实时尾迹支持姿态箭头与显隐开关（尾迹缓冲扩为 6D 位姿）。
- 改进：3D 点云优先加载 color-grid pair（`body_rgb.png` + `pc_rgb.ply`）。
- 改进：模型下拉改为服务端 ModelList 动态拉取（新增 `skin_seg`；超时 1 s→5 s，
  失败时刷新重试）；相机下拉当前项高亮，修复命令通道响应错位。
- 改进：状态页机械臂类型与轨迹生成页机型双向同步。
- 课程：同步平台艾灸目录 8 门 AJ 课程。
- 数据：更新 `Deyee_Robot_03` 运行点位。
- 构建：修复截图工具工程文件（补缺失源文件、链视觉仓 OpenNI2）；新增发布仓组装脚本。
- 包：`releases/2026-12-08/`（源提交 `33c3a4bf`，master）。
- 已知限制：两平台未在真机环境完成冒烟测试；Windows 真机需自行提供官方
  `OpenNI2.dll` 与 Astra 驱动；3D 实时末端与人体点云的基座系一致性仍需现场核对
  （见主仓 `docs/3D实时末端与力显示-现场验证单.md`）。

## 2026-11-19

- 新增：首个 Windows x64 + Linux x86_64 双平台交付包。
- Windows：Qt 5.15.2（MinGW 8.1）、OpenCV 4.5.5（core/imgproc/imgcodecs）、
  MinGW 10.3 posix 运行时；课程树与运行时数据随包。
- Linux：Release 二进制（x86_64），Qt/OpenCV/fmt 使用系统依赖，OpenNI2 随包。
- 已知限制：两平台均未在真机环境完成冒烟测试；Windows 真机需自行提供官方
  `OpenNI2.dll` 与 Astra 驱动。
