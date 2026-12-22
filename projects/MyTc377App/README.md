# MyTc377App（逐飞 TC377 开源库 + iLLD + TriCore GCC）

把**逐飞 TC377 开源库（Seekfree_TC377_Opensource_Library，ADS/TASKING 工程）**移植到 **TriCore GCC 13.4.1 + VS Code AURIX™ Debugger** 的工程。

当前示例程序来自逐飞例程 **E01_gpio_demo**（`user/cpu0_main.c`）：初始化时钟/调试串口、初始化核心板 LED/KEY/SWITCH，主循环按键控制 LED 流水灯。若你的板子不是逐飞 TC377 核心板，请按实际引脚改 `user/cpu0_main.c` 里的 `LEDx`/`KEYx` 宏。

> 状态：**编译/链接已实测通过**（2026-12-22）；**尚未在真实硬件/探头上验证**（本机暂无 miniWiggler）。上电前请先确认板子供电和引脚定义。

## 目录

```text
MyTc377App/
├─ .vscode/
│  ├─ launch.json          # AURIX Debug (TC377)：device=TC37x，烧录 build/app.hex
│  └─ tasks.json           # Ctrl+Shift+B -> python tools/build.py
├─ debug/my_board.cfg      # 板级脚本（最小版，无安全 SBC）
├─ user/                   # 逐飞 E01 例程：cpu0_main.c / cpu1_main.c / cpu2_main.c / isr.c
├─ code/                   # 逐飞用户代码目录（build.py 会编译 code/*.c，当前为空）
├─ libraries/
│  ├─ zf_common/           # 逐飞公共库
│  ├─ zf_components/       # 逐飞组件库
│  ├─ zf_driver/           # 逐飞驱动库（gpio/uart/spi/pwm/pit/dma...）
│  ├─ zf_device/           # 逐飞设备库（摄像头/IMU/屏幕...）
│  └─ infineon_libraries/  # 英飞凌 iLLD（TC37A，含 Ssw 启动代码与 Configurations）
├─ tools/
│  ├─ build.py             # 编译 + 链接 + 生成 app.hex
│  ├─ include.rsp          # 头文件包含路径（-I），由原 ADS .cproject 转换
│  └─ illd_sources.txt     # 参与编译的 iLLD 源文件清单（按原 ADS 排除项筛选，116 个）
├─ TC377_Library.ld        # GNU ld 链接脚本（按 Lcf_Tasking_Tricore_Tc.lsl 布局改写）
├─ trapvec.S               # CPU0/1/2 trap 向量表（各 0x100 字节清零）
└─ build/                  # app.elf / app.hex / app.map / obj/ / tmp/
```

## 怎么用

1. 重启 VS Code 后打开本文件夹 `MyTc377App`。
2. 按 **Ctrl+Shift+B**（任务 `Build TC377 (Seekfree + iLLD)`），应输出：
   - `build/app.elf`（带 `-g` 调试信息）
   - `build/app.hex`（烧录用）
   - `build/app.map`
   - 当前实测大小：`text=69832, data=1800, bss=2632`
3. 串口/调试终端：默认按 `Debug` 配置编译。清理重建可在终端运行 `python tools/build.py clean`。
4. **编译环境自动识别与临时目录**：
   - `tools/build.py` 会按顺序在环境变量 `TRICORE_GCC_BIN`、工程/仓库/父目录及 `deploy_state.json`、相关目录下的 `tricore-gcc-*\bin`、以及当前进程 PATH（含系统/用户 PATH 继承值）中寻找 `tricore-elf-gcc`，无需手动配置 PATH；找不到时会打印明确错误而不是 traceback；
   - 编译临时文件统一写入 `build/tmp`：`build.py` 会把 `TMP`、`TEMP`、`TMPDIR` 设为该目录，`clean` 时保留/重建它。即使系统 Temp 目录报 `Permission denied`，也能正常编译。
5. 左侧 **运行和调试（Ctrl+Shift+D）** 选择 `AURIX Debug (TC377)` 按 F5：
   - 没有 miniWiggler 时报 `TAS: no device connected` 属于预期；
   - 有探头后会烧录 `build/app.hex` 并停在入口（`stopOnEntry: true`）。

## 从 ADS/TASKING 移植到 GCC 的改动

原逐飞库是 ADS（TASKING 编译器）工程，做了以下最小改动才可用 TriCore GCC 编译：

1. **`TC377_Library.ld`**：按原 `Lcf_Tasking_Tricore_Tc.lsl` 改写为 GNU ld 脚本：
   - `.start` 放在 PFlash0 基址 0x80000000（CPU 复位从非缓存别名 0xA0000000 取指，对应 BMHD `stad=0xA0000000`）；
   - `.start_cpu1` = 0x80300200、`.start_cpu2` = 0x80300220（`__START1/__START2` 用 0xA0300200/0xA0300220）；
   - trap 表 0x80000100、0x80300000、0x80300100；中断向量表 0x802FE000 / 0x805FC000 / 0x805FE000，256 个槽 × 32 字节，`.intvec_tc*_<prio>` 按优先级精确落位；
   - DSRAM 栈/CSA/堆地址与 LSL 一致（CPU0/1: USTACK 0x800、ISTACK 0x400、CSA 0x2000；CPU2 同理放在 96K DSRAM2 顶部）；
   - 生成 GNU 启动代码 `Ifx_Ssw_C_Init` 需要的 `__clear_table`/`__copy_table`（清 `.bss`、搬 `.data` 从 PFlash 到 DSRAM0）；
   - BMHD 段放在 UCB 地址 0xAF400000 起（orig/copy 共 8 个）。
2. **`trapvec.S`**：新增 CPU0/1/2 trap 向量表清零占位（原 LSL 用 fill=0 生成）。
3. **`user/cpu0_main.c`、`cpu1_main.c`、`cpu2_main.c`、`libraries/zf_driver/zf_driver_dma.c`**：给 TASKING 专用的 `#pragma section ...` 加上 `#ifdef __TASKING__` 保护（GCC 不认该语法）；变量统一落到 `.data/.bss`，由链接脚本放进 DSRAM0。原 CPU1/2 的 `cpu1_dsram`/`cpu2_dsram` 段被合并到 DSRAM0（其他核可经 SRI 访问，功能等价；如需严格分核放置可再扩展链接脚本）。
4. **`user/isr_config.h`**：`*_INT_VECTAB_NUM` 宏原为 `(int)SERVICE > 0 ? ... : ...` 的三元表达式，GCC 的 `IFX_INTERRUPT` 内联汇编无法把它字符串化为向量表号，已改为数字 `0`（当前所有中断服务提供者都是 CPU0 或 DMA，向量表 0）。**如果以后把某个 `*_INT_SERVICE` 改成 `IfxSrc_Tos_cpu1/cpu2`，要同时把对应 `*_INT_VECTAB_NUM` 改为 `1`/`2`。**
5. 编译参数用 `-D__HIGHTEC__`，让 iLLD 走它自带的 GNU 编译分支（`CompilerGnuc.*` / `Ifx_Ssw_CompilersGnuc.h`）；`-mtc162` 对应 TC377 的 TC1.6.2 架构。

## 注意 / 未验证项

- **BMHD/UCB**：`build/app.hex` 里包含 0xAF400000 起的 BMHD（UCB 区）。AURIX Debugger 的 Flash Target **不会**自动烧写 HEX 里的 UCB 记录；空白芯片要正常从 Flash 启动，通常需在扩展里用 **Show UCBs → Compare with HEX / 写入**（`launch.json` 加 `"ucbWrite": true` 并按提示确认），或借助已烧好 BMHD 的芯片。写 UCB 有风险，先确认再操作。
- **`zf_device_config.a`** 是 TASKING 编译的库，GCC 未链接它；E01 不需要。若以后用到摄像头等依赖它的设备，需要找源码/重新编译或用 GCC 重新生成。
- **未实测**：时钟/PLL、闪存启动、LED/按键、串口输出、中断、调试连接都还没有在真实 TC377 板子上跑过；目前只保证 ELF 结构、入口地址、向量表、初始化表、HEX 地址段经检查正确。
- 如果 `Ctrl+Shift+B` 报 `python` 找不到，确认 VS Code 重启过（用户 PATH 已包含 Python 和 TriCore GCC）。
