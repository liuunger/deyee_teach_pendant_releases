# 变更记录

## 2026-11-19

- 新增：首个 Windows x64 + Linux x86_64 双平台交付包。
- Windows：Qt 5.15.2（MinGW 8.1）、OpenCV 4.5.5（core/imgproc/imgcodecs）、
  MinGW 10.3 posix 运行时；课程树与运行时数据随包。
- Linux：Release 二进制（x86_64），Qt/OpenCV/fmt 使用系统依赖，OpenNI2 随包。
- 已知限制：两平台均未在真机环境完成冒烟测试；Windows 真机需自行提供官方
  `OpenNI2.dll` 与 Astra 驱动。
