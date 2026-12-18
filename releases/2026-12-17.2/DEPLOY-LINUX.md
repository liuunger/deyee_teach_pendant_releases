# Linux x86_64 构建与部署

- 构建机：按 Ubuntu 版本分别构建（22.04 / 24.04）
- 目标：Linux x86_64（ELF 64-bit）
- 脚本：`tools/build_linux64.sh`
- 产物：`build-linux64/deyee_teach_pendant`（Release）+ `dist/linux-x64/`

## 1. 产物

本版本按构建用 Ubuntu 版本分为两个变体（同一源提交，仅构建环境不同）：

```
releases/2026-12-17.2/
├─ ubuntu22.04-x64/               Ubuntu 22.04 构建（glibc 2.35 / libfmt8 / OpenCV 4.5d）
└─ ubuntu24.04-x64/               Ubuntu 24.04 构建（glibc 2.38 / libfmt9 / OpenCV 4.6）
```

每个变体目录结构如下（`dist/linux-x64/` 为其构建输出名）：

```
├─ run.sh                         启动脚本（切到 app/，注入随包 OpenNI2 路径）
├─ app/
│  ├─ deyee_teach_pendant         Release 二进制（ELF 64-bit x86-64）
│  ├─ OpenNI2/lib/                随包 OpenNI2（libOpenNI2.so + orbbec/OniFile 驱动）
│  ├─ config/course/input/        课程树
│  └─ deyee_vision_system/config/vision_setting.json
└─ data/                          Robot_Name.txt、标定点位、三个机型数据
```

## 2. 运行

```bash
cd releases/2026-12-17.2/ubuntu22.04-x64   # 24.04 机器用 ubuntu24.04-x64
./run.sh
```

`run.sh` 做两件事：

1. `cd app/`——程序里 `Robot_Name.txt` 等按 `../data/` 取；
2. `LD_LIBRARY_PATH=app/OpenNI2/lib:...`——优先使用随包的 OpenNI2，
   不依赖编译机上的 RPATH（二进制的 RUNPATH 指向构建机的视觉仓路径，
   在别的机器上不存在；LD_LIBRARY_PATH 对 DT_RUNPATH 优先）。

视觉数据根目录仍按 `common/vision_paths.hpp` 解析：
`DEYEE_VISION_ROOT` → exe 同级 `deyee_vision_system/` → 上两级 → 历史路径。
真机联调时把视觉服务的 `data/` 合并进 `app/deyee_vision_system/`，或设置环境变量。

## 3. 系统依赖

Qt / OpenCV / fmt 使用系统包（与现有 Linux 现场部署一致），未打入包内；
依赖版本须与变体的构建系统一致：

| 依赖 | Ubuntu 22.04 包 | Ubuntu 24.04 包（参考） | 说明 |
|------|-----------------|------------------------|------|
| Qt 5.15 | `libqt5core5a` `libqt5gui5` `libqt5widgets5` `libqt5network5` `libqt5concurrent5` `libqt5opengl5` | `libqt5core5t64` `libqt5gui5t64` `libqt5widgets5t64` `libqt5network5t64` `libqt5concurrent5t64` `libqt5opengl5t64` | GUI/网络/GL |
| Qt 平台插件 | `qt5-gtk-platformtheme` 或 `libqt5gui5` 自带 `platforms/libqxcb.so` | 同左 | X11 |
| OpenCV 4.5 / 4.6 | `libopencv-core4.5d` 及各模块运行库（`libopencv-*4.5d`） | `libopencv-core406t64` 及各模块运行库（`libopencv-*406t64`） | 链接了 pkg-config 全模块 |
| fmt | `libfmt8` | `libfmt9` | spdlog 外部 fmt |
| OpenGL | 系统 Mesa/显卡驱动 | 同左 | 3D 页面 |

OpenNI2 **已随包**，无需系统安装；Astra 相机的 udev 规则/权限仍需按 Orbbec 驱动安装说明配置。

一次性安装（开发机参考）：

```bash
sudo apt install qtbase5-dev libqt5opengl5-dev libopencv-dev libfmt-dev
```

## 4. 构建

```bash
tools/build_linux64.sh
```

脚本等价于：

```bash
mkdir -p build-linux64
cd build-linux64
/usr/lib/qt5/bin/qmake ../deyee_teach_pendant.pro   # 默认 Release
make -j$(nproc)
```

> 注意：qmake 缺省是 release；若需要 Debug，显式加 `CONFIG+=debug` 并换独立构建目录，
> 不要与 `Debug/` 影子目录混用。

## 5. 验证状态

已验证：

- 全量编译 0 error，产出 ELF 64-bit x86-64；
- `ubuntu22.04-x64` 在本机（Ubuntu 22.04，glibc 2.35 / fmt8 / OpenCV 4.5d）通过离屏冒烟：
  `QT_QPA_PLATFORM=offscreen timeout 6 ./run.sh` 持续运行到超时（exit 124），
  主题加载成功，`ldd` 无 `not found`；
- `ubuntu24.04-x64` 为原 Ubuntu 24.04 构建产物，`ldd` 确认需要 glibc 2.38 / fmt9 / OpenCV 4.6，
  需在 Ubuntu 24.04 上运行（本机 22.04 无法加载，属预期）。

未验证：

- 真实 X11/桌面环境下的界面渲染与 3D 页面；
- 与机器人控制器 TCP 联调、Astra 相机采集。
