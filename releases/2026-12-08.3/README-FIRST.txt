Deyee 示教器交付包（Windows x64 + Linux x86_64）
=================================================

目录：
  windows-x64/        Windows 版
                      真机：双击 run.bat
                      只看界面：双击 run-ui-only.bat
                      真机前必须补 app\OpenNI2.dll（详见 windows-x64\READ-ME-FIRST.txt）

  linux-x64/          Linux 版（x86_64）
                      运行：cd linux-x64 && ./run.sh
                      OpenNI2 已随包，无需另补

  DEPLOY-WINDOWS.md    Windows 构建/部署/依赖细节
  DEPLOY-LINUX.md      Linux 构建/部署/系统依赖细节

两个平台的课程树、data/ 目录与视觉数据路径规则一致，详见各自 DEPLOY 文档。
