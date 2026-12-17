Deyee 示教器交付包（Linux x86_64，deyee / bit 双版本）
=====================================================

目录：
  linux-x64-deyee/    默认视觉根目录 deyee_vision_system（相对 exe 同级/上一级/上两级查找）
                      包内配置：app/deyee_vision_system/config/vision_setting.json
  linux-x64-bit/      默认视觉根目录 bit_vision_system（相对 exe 同级/上一级/上两级查找）
                      包内配置：app/bit_vision_system/config/vision_setting.json

运行：
  cd linux-x64-deyee && ./run.sh   # 或 linux-x64-bit
  OpenNI2 已随包，无需另补

视觉目录选择：
  默认按相对路径自动查找对应视觉根目录；也可在 3D 页底栏点「视觉目录…」
  手动选择目录（保存到 app/config/vision_root.json，重启生效），或用环境变量
  DEYEE_VISION_ROOT 临时覆盖。
