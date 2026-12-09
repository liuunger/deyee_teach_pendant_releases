@echo off
chcp 65001 >nul
cd /d "%~dp0app"
if exist "OpenNI2.dll" (
  echo [提示] 检测到 app\OpenNI2.dll，按真机模式启动。
  start "" "deyee_teach_pendant.exe"
  goto :eof
)
copy /y "..\ui-only\OpenNI2.dll" "OpenNI2.dll" >nul
echo [界面自检模式] 已临时放入 OpenNI2 空实现，相机功能不可用。
echo 真机联调请删除 app\OpenNI2.dll，放入官方 OpenNI2.dll 与 OpenNI2\Drivers\*.dll。
start "" "deyee_teach_pendant.exe"
