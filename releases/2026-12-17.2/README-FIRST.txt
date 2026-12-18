Deyee 示教器交付包（Linux x86_64）
==================================

按本机 Ubuntu 版本选择目录（两目录均自带 OpenNI2，无需另补）：
  ubuntu22.04-x64/    Ubuntu 22.04 构建（glibc 2.35 / fmt8 / OpenCV 4.5d）
                      运行：cd ubuntu22.04-x64 && ./run.sh
  ubuntu24.04-x64/    Ubuntu 24.04 构建（glibc 2.38 / fmt9 / OpenCV 4.6）
                      运行：cd ubuntu24.04-x64 && ./run.sh
  DEPLOY-LINUX.md     Linux 构建/部署/系统依赖细节

视觉服务地址：
  单一版本，不再区分 deyee / bit。程序会自动探测相对 exe 的
  deyee_vision_system/ 与 bit_vision_system/；也可在状态栏点击
  「选择视觉目录…」切换并保存（写入 app/config/vision_root.json），
  选择后所有页面立即生效。
