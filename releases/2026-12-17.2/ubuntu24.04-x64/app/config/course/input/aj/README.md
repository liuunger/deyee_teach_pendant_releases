# `aj/` —— 艾灸课程（统一新契约，2026-10-29）

本目录放全部 AJ 课程（17 门），**不再分 `acupoint/` / `acupoint_dynamic/` 子目录**。

文件名前缀 `aijiu_acu_` / `aijiu_pixel_` **只给人看**；机器判据是文件里的
`course.machine`、`course.input_type` 与段内容。

```
aj/
├── aijiu_acu_Moxa_Back_AnShen.json
├── aijiu_acu_Moxa_Back_BaLiao.json
├── aijiu_acu_Moxa_Back_FengHan.json
├── aijiu_acu_Moxa_Back_JianJing.json
├── aijiu_acu_Moxa_Back_JianPi.json
├── aijiu_acu_Moxa_Back_WenShen.json
├── aijiu_pixel_Moxa_A.json
├── aijiu_pixel_Moxa_B.json
├── aijiu_pixel_Moxa_C.json
└── aijiu_acu_Moxa_P{1..8}_*.json   # 2026-12-04 平台目录导入（见文末）
```

## 输入格式

```json
{
    "version": 1,
    "course": {
        "input_type": "acu",
        "machine": "aj",
        "name": "aijiu_acu_Moxa_Back_BaLiao",
        "recognition": { "head_direction": "auto", "view": "back" },
        "segments": [
            {
                "point_refs": ["BL31_L", "BL31_R", "BL32_L", "BL32_R",
                                "BL33_L", "BL33_R", "BL34_L", "BL34_R"],
                "technique": "Suspended_Moxibustio",
                "time": 3,
                "type": "point"
            },
            {
                "point_refs": ["BL31_L", "BL31_R", "BL32_L", "BL32_R",
                                "BL33_L", "BL33_R", "BL34_L", "BL34_R"],
                "technique": "Meridian_Moxibustio",
                "time": 12,
                "type": "path"
            }
        ]
    }
}
```

| 字段 | 规则 |
|---|---|
| `machine` | 恒 `"aj"` |
| `name` | 必须等于文件名主名（含 `aijiu_*_` 前缀） |
| `input_type` | `"acu"`（`point_refs` 为穴位 code）或 `"pixel"`（`point_refs` 为 `[col,row]`） |
| `recognition` | 可选：`view` + `head_direction`，只给示教器做识别下拉默认值；服务端不消费。**旧键 `acupoint` 已删除，出现即拒** |
| `type` | `"point"`（逐穴位取位姿）或 `"path"`（点连成路径密化）；AJ **不允许 `transition`** |
| `point_refs` | 必填非空；形状由 `input_type` 决定 |
| `technique` | 必填、字符串；必须是词表 key（见下表） |
| `time` | 必填、非负整数；**每穴位**（point）或**整段**（path）的运行时长；视觉侧只中转 |
| `number_repeat` | AJ 不使用（RN 才用） |
| `type` / `point_refs` 之外的旧键 | `coordinate` / `role` / `output_kind` / `times` / `acu_refs` 一律拒 |

## 灸法词表（`config/techniques.json`）

| key | 中文名 | 段类型 |
|---|---|---|
| `Suspended_Moxibustio` | 悬浮灸 | point |
| `Sparrow-Peck Moxibustion` | 雀啄灸 | point |
| `Recoprocal_Moxibustio` | 往复灸 | point |
| `Rotary_Moxibustio` | 回旋灸 | point |
| `Meridian_Moxibustio` | 循经灸 | path |

每门课当前为「每个手法一段」：4 个 point 段 + 1 个 path 段，`time` 为占位值 3/2/2/3/12。

## 输出（traces.json）

每条轨迹：`type`（point/path/transition）+ `number_repeat` + `time`（有则写）+ `technique`
+ `segments`。**AJ 不产出 `transition`**，也不再出现 `name` / `kind` / `pose` / `repeat`。

## 客户端要做什么

1. **要不要识别**：`input_type == "acu"` 且任一段 `point_refs` 非空。
2. **怎么识别**：读 `course.recognition` 预填下拉（可改）；旧键 `acupoint` 会被服务端拒。
3. 发 `Gen>RecogImage` → `metadata.acupoints`；叠加显示、整体刚性调整 → 2×3 仿射矩阵。
4. 发 `Set>InitParams`，带上 `Params.Acupoints`、`Params.AcupointTransform` 与课程原文；
   `course_type` 发 `acupoint`（pixel）或 `acupoint_dynamic`（acu）。

> ⚠ **图内 ≠ 人体内**：解析只做图像矩形出界校验；「图内但落人体外」的点会在 Phase3 被拒。
> 客户端不要假设「没报错 = 每个穴位都能灸」。

## ⚠ 选穴内容需专业复核

课程**格式**已验证（契约合规、code 真实存在、端到端跑通），但**穴位组合是按常见背部艾灸处方拟的，
未经执业中医师复核**。上线前请按临床实际与 GB/T 12346 核定选穴、顺序与施灸时长。

| 课程 | 拟的用途 | 穴位（顺序即 `point_refs` 顺序） |
|---|---|---|
| `Moxa_Back_FengHan`  | 解表散寒（风门、肺俞配大椎） | 大椎 GV14 → 风门 L/R → 肺俞 L/R |
| `Moxa_Back_AnShen`   | 宁心安神（心俞、厥阴俞配神道） | 神道 GV11 → 厥阴俞 L/R → 心俞 L/R |
| `Moxa_Back_JianPi`   | 健脾和胃（脾俞、三焦俞、大肠俞） | 脾俞 L/R → 三焦俞 L/R → 大肠俞 L/R |
| `Moxa_Back_WenShen`  | 温肾壮腰（肾俞、命门、志室） | 命门 GV4 → 肾俞 L/R → 志室 L/R |
| `Moxa_Back_JianJing` | 肩颈舒筋（大椎、肩井、天宗） | 大椎 GV14 → 肩井 L/R → 天宗 L/R |
| `Moxa_Back_BaLiao`   | 腰骶／八髎 | 上髎 L/R → 次髎 L/R → 中髎 L/R → 下髎 L/R |

顺序规则：**先督脉（中线），再自上而下、每对先左后右**。

---

## 平台艾灸目录导入（2026-12-04）

`course.md`（平台目录接口响应，JSON 内容）经 `tools/import_aijiu_catalog.py` 拆成本目录下 8 门课：

| 文件 | 平台产品 | 部位(view) | 段数 |
|---|---|---|---|
| `aijiu_acu_Moxa_P1_YaoShen` | 腰肾部 | back | 4 |
| `aijiu_acu_Moxa_P2_QuanFu` | 全腹部 | abdomen | 4 |
| `aijiu_acu_Moxa_P3_BeiBu` | 背部 | back | 4 |
| `aijiu_acu_Moxa_P4_XiaFu` | 下腹部 | abdomen | 4 |
| `aijiu_acu_Moxa_P5_XiGuanJie` | 膝关节 | leg_front | 4 |
| `aijiu_acu_Moxa_P6_TunBu` | 臀部 | back | 4 |
| `aijiu_acu_Moxa_P7_JianJing` | 肩颈 | back | 4 |
| `aijiu_acu_Moxa_P8_TuiBei` | 腿背面 | leg_back | 4 |

映射规则：

- `partCode` → view：64→abdomen、65→back、66→leg_front、67→leg_back。
  臀部产品用 `back`（`buttock` 视图不含腰奇穴/长强穴）。
- `aiJiuModes[].mode` → 灸法（**平台未定义枚举，以下为约定**）：
  - `1` → `Rotary_Moxibustio`（回旋灸，point，`time = eachTime`）
  - `2` → `Sparrow-Peck Moxibustion`（雀啄灸，point，`time = eachTime`）
  - `5` → `Meridian_Moxibustio`（循经灸，path，`time = allTime` 整段）
- 穴位 `M/L/R + 中文名` → 国标 code（`M` 无后缀，`L/R` 加 `_L/_R`），码表以
  `detection/models/acupoint/acupoint_json.cpp` 为唯一真源。
- **段的顺序与 `acuNames` 顺序完全按平台原样**，未重排。

重新生成：

```bash
python3 tools/import_aijiu_catalog.py            # 默认读 config/course/input/aj/course.md
python3 tools/import_aijiu_catalog.py --dry-run  # 只打印不落盘
```

> ⚠ 平台若确认 `mode 1/2` 对应关系不同，只改脚本里的 `TECHNIQUE_BY_MODE` 一处并重跑即可。
