# Windows x64 交叉编译与部署说明

- 构建机：Ubuntu 22.04（无 Windows、无 Wine、无 sudo）
- 目标：Windows x64（PE32+）
- 一键脚本：`tools/build_win64.sh`
- 产物：`dist/windows-x64/`

## 1. 结论与产物

已在 Linux 上完成全量交叉编译，产出：

```
build-win64/release/deyee_teach_pendant.exe   # PE32+ x86-64，3.1 MB
dist/windows-x64/                             # exe + Qt/OpenCV/MinGW 运行时 + 配置/数据
```

exe 的非系统 DLL 依赖：

```
Qt5Core/Gui/Widgets/Network, libopencv_{core,imgproc,imgcodecs}455,
libstdc++-6 / libgcc_s_seh-1 / libwinpthread-1, OpenNI2.dll, WS2_32.dll
```

除 `OpenNI2.dll` 外均已随包提供。

## 2. 关键工程决策

### 2.1 用宿主 qmake 生成 Windows Makefile

Qt 官方 Windows 包里的 `qmake.exe`、`moc.exe` 都是 PE，Linux 无法运行。方案：

- 用宿主 `/usr/lib/qt5/bin/qmake`（5.15.3）；
- `-qtconf` 把目标头文件/库/插件指到 Windows Qt 5.15.2；
- `-spec` 指向自定义 `win64-cross-g++`（由 `win32-g++` 派生，工具链换成 mingw）；
- `moc/uic/rcc` 仍用宿主 Qt 5.15.3（与 5.15.2 仅补丁级差异，本工程未使用新特性）。

**两个必须注意的坑**（都踩过）：

1. Ubuntu 的 `/usr/bin/qmake` 是 `qtchooser` 包装器，会把 `-qtconf` 误解析成
   `-qt conf` 并报 `could not find a Qt installation of 'conf'`。必须直接调用
   `/usr/lib/qt5/bin/qmake`。
2. `qt.conf` 里的 `HostData` 必须指向**目标 Qt 根**。`qt_config.prf` 用
   `$$[QT_HOST_DATA]/mkspecs/qconfig.pri` 读取目标配置；若指向宿主 Qt，会把 Linux
   的 qconfig 带进来，典型症状是链接行多出 Linux 才有的 `-lGL`。

### 2.2 mkspec 的 Windows → GNU make 适配

`win32-g++` 默认生成 cmd 风格命令（`del`、`copy`、`if not exist`）。自定义 spec 里
把它们覆盖为 `rm -f`、`cp -f`、`test -d`、`mkdir -p`，这样 Linux 的 GNU make 可以直接执行。

### 2.3 OpenCV 只编三个模块

代码实际只用到 `core / imgproc / imgcodecs`（无 highgui、videoio），交叉编译时
`-DBUILD_LIST=core,imgproc,imgcodecs`，产物约 21 MB。

**windres 坑**：解包到用户目录的工具链不在 `/usr` 下，windres 自带预处理器既找不到
`winver.h`，也不定义 `_WIN32/_WIN64`。必须给：

```cmake
-DCMAKE_RC_FLAGS="-I$MWINC -D_WIN32 -D_WIN64"
```

### 2.4 fmt：头文件模式

`spdlog/tweakme.h` 打开了 `SPDLOG_FMT_EXTERNAL`，Linux 链接系统 `libfmt`。Windows
侧不另建 libfmt，直接定义 `FMT_HEADER_ONLY`（fmt 8.1.1 支持），只引入头文件。

### 2.5 头文件引用的隔离

工程里有两种写法：`#include <boost/...>`、`#include <fmt/...>`，以及
`#include "eigen3/Eigen/Dense"`（后者在 Linux 靠系统 `/usr/include` 兜底）。

交叉编译**不能**把宿主 `/usr/include` 整体加入搜索路径（会命中 glibc 的 `sys/*.h`）。
做法是建一个只含所需头文件根的目录：

```
third_party/win64/include/
├─ boost  -> /usr/include/boost
├─ eigen3 -> /usr/include/eigen3
└─ fmt    -> /usr/include/fmt
```

### 2.6 OpenNI2：MSVC 导入库 → 只链 C API

视觉仓的 `OpenNI2.lib` 是 MSVC 产物：

- `oni*` 是 C ABI，MinGW **可以**直接链接；
- C++ 接口是 MSVC 修饰名，MinGW 链接不了。

因此新增 `collector/openni2_win_compat.h`：用 `OniCAPI.h` 在 Windows 下重新实现
`CameraCapture` 用到的那一小撮 C++ 接口（Device / VideoStream / VideoFrameRef /
VideoMode / Array / NewFrameListener / OpenNI 静态方法），上层 `camera_capture.cpp/.h`
在 Linux/Windows 保持同一份源码。

两个细节：

- OpenNI 的 `OniPlatform.h` 对 Windows 强制要求 `_MSC_VER >= 1300`；适配层在 include
  前后临时定义/还原 `_MSC_VER`，**不要**把它加进全局 DEFINES（否则 Qt/系统头会误判编译器）；
- 适配层已用真机导入库做过链接验证：exe 对 `OpenNI2.dll` 的 18 个导入符号与
  `OpenNI2.lib` 完全一致。

### 2.7 网络层

`tcp_async_client.cpp` 原先直接调用 POSIX `connect/select/errno`，且只有 include 被
`#ifdef __linux__` 包住。Windows 分支改为：

- `WSAGetLastError()`；`WSAEINPROGRESS/WSAEWOULDBLOCK/WSAECONNREFUSED`；
- `select` 第一个参数传 0（Windows 忽略）；
- `getsockopt` 的缓冲区转 `char*`、长度类型 `int`。

其余网络代码基于 boost::asio，跨平台无需改动。

### 2.8 视觉数据路径

旧代码硬编码 `/home/deyee/...`、`/home/unger/...`。新增 `common/vision_paths.hpp`，
解析顺序：

1. `DEYEE_VISION_ROOT` 环境变量；
2. exe 同级 `deyee_vision_system/`；
3. exe 上一级/上两级（兼容 Linux `Debug/` 影子构建）；
4. 各调用点原来的 Linux 绝对路径（兜底，保持现场行为）。

已接入：`ConfigService`、`page_trace`、`page_forcesensor`、`page_3Dshow`、
`page_trajectorygen`、`page_3dvisioncal`。

## 3. 构建

```bash
tools/build_win64.sh                 # 首次：装工具链/下 Qt/编 OpenCV/编主工程/组装
SKIP_DEPS=1 tools/build_win64.sh     # 之后：只重编主工程并组装
```

> Windows 脚本只产出 `dist/windows-x64/`，不再单独打 zip；双平台合并压缩包由
> `tools/build_linux64.sh` 统一生成（见 `docs/linux-build-and-deploy.md`）。

依赖均装在用户目录（无需 sudo）：

| 路径 | 内容 |
|------|------|
| `$HOME/.local/opt/mingw64` | mingw-w64 GCC 10.3 posix（Ubuntu deb 解包） |
| `$HOME/.local/opt/qt-win` | Qt 5.15.2 win64_mingw81 |
| `$HOME/.local/opt/winsrc` | OpenCV 源码与构建目录 |
| `third_party/win64/opencv` | OpenCV 安装产物（gitignore） |

## 4. 部署（交付包）

双击 `run.bat` 启动。脚本会先 `cd app` 再启动 exe——程序里 `Robot_Name.txt` 等按
`../data/` 取，**不能直接双击 exe**。

只做界面自检、且手头还没有官方 DLL 时，可双击 `run-ui-only.bat`：它会在
`app/OpenNI2.dll` 不存在时自动放入 `ui-only/OpenNI2.dll` 空实现并启动；若已放官方
DLL，则按真机模式启动（不会覆盖）。

### 4.1 OpenNI2 运行时（必需，仓库未随附）

视觉仓只有 MSVC 的 `OpenNI2.lib`，**没有 Windows 运行时 DLL**。exe 对 `OpenNI2.dll`
是静态导入，缺少时 exe 根本无法启动。

从已安装 Orbbec/Astra 驱动的 Windows 机器拷贝：

```
app/OpenNI2.dll
app/OpenNI2/Drivers/orbbec.dll
app/OpenNI2/Drivers/OniFile.dll      （可选，回放用）
```

`OpenNI.ini`、`Drivers/*.ini` 已随包提供。

只做界面自检时，可用 `ui-only/OpenNI2.dll`（`tools/openni2_stub/openni2_stub.c`
编出的空实现）临时顶替：程序能启动，相机页会明确报“未找到设备”。
**真机采集前必须换回官方 DLL。**

### 4.2 Qt / OpenGL

Qt 5.15.2 Windows 版默认动态 OpenGL（ANGLE / 软件回退），需随包：

```
libEGL.dll  libGLESv2.dll  opengl32sw.dll  d3dcompiler_47.dll
```

已包含。`qt.conf` 指定插件目录为 exe 同级。

### 4.3 配置与数据

- 课程树：`app/config/course/input/<机型>/...`（exe 同级，程序找不到 `.pro` 锚点时回落于此）；
- 视觉数据：`app/deyee_vision_system/`，或设置 `DEYEE_VISION_ROOT`；
- 示教器数据：`data/`（与 `app/` 同级，供 `../data/` 相对路径使用）。

## 5. 验证状态

已验证：

- 主工程 0 error 全量交叉编译，链接产出 `PE32+ x86-64`；
- exe 导入表完整（除需外部提供的 `OpenNI2.dll`，其 18 个符号已与导入库逐一对齐）；
- 交付包非系统 DLL 依赖闭合；
- OpenCV/Qt/MinGW 运行时版本与产物布局核对。

未验证（构建机没有 Windows/Wine）：

- Windows 实机启动、`qwindows` 平台插件加载、界面渲染；
- 机器人控制器 TCP 联调、Astra 相机采集、3D 页面 OpenGL。

建议到 Windows 机器后按顺序冒烟：

1. 用 `ui-only/OpenNI2.dll` 启动，确认主窗口与页面切换；
2. 换官方 `OpenNI2.dll`，确认相机采集；
3. 连机器人控制器，验证点位/轨迹下发与状态订阅；
4. 3D 页面验证 OpenGL（若黑屏，复用历史排查结论：先查显卡驱动/GL 上下文，
   再试 `QT_OPENGL=software`）。
