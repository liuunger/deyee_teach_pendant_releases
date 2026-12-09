# Linux x86_64 构建与部署

- 构建机：Ubuntu 22.04 x86_64
- 目标：Linux x86_64（ELF 64-bit）
- 脚本：`tools/build_linux64.sh`
- 产物：`build-linux64/deyee_teach_pendant`（Release）+ `dist/linux-x64/`

## 1. 产物

```
dist/linux-x64/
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
cd linux-x64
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

Qt / OpenCV / fmt 使用系统包（与现有 Linux 现场部署一致），未打入包内：

| 依赖 | Ubuntu 22.04 包 | 说明 |
|------|-----------------|------|
| Qt 5.15 | `libqt5core5a` `libqt5gui5` `libqt5widgets5` `libqt5network5` `libqt5concurrent5` `libqt5opengl5` | GUI/网络/GL |
| Qt 平台插件 | `qt5-gtk-platformtheme` 或 `libqt5gui5` 自带 `platforms/libqxcb.so` | X11 |
| OpenCV 4.5 | `libopencv-core4.5d` 及各模块运行库（`libopencv-*4.5d`） | 链接了 pkg-config 全模块 |
| fmt | `libfmt8` | spdlog 外部 fmt |
| OpenGL | 系统 Mesa/显卡驱动 | 3D 页面 |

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

- 全量编译 0 error，产出 ELF 64-bit x86-64（Release 3.8 MB）；
- 交付包通过离屏冒烟：`QT_QPA_PLATFORM=offscreen timeout 8 ./run.sh` 持续运行到超时
  （exit 124），主题加载成功，无缺失动态库；
- `ldd` 无 `not found`。

未验证：

- 真实 X11/桌面环境下的界面渲染与 3D 页面；
- 与机器人控制器 TCP 联调、Astra 相机采集。
