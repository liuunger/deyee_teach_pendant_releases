Deyee 示教器交付包（Linux x86_64）
==================================

目录：
  linux-x64/          Linux 版（x86_64）
                      运行：cd linux-x64 && ./run.sh
                      OpenNI2 已随包，无需另补
  DEPLOY-LINUX.md     Linux 构建/部署/系统依赖细节

视觉服务地址：
  单一版本，不再区分 deyee / bit。程序会自动探测相对 exe 的
  deyee_vision_system/ 与 bit_vision_system/；也可在状态栏点击
  「选择视觉目录…」切换并保存（写入 app/config/vision_root.json），
  选择后所有页面立即生效。
