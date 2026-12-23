# MyTc264App（逐飞 TC264 开源库 + iLLD + TriCore GCC）

把**逐飞 TC264 开源库（TC26xB）**的 E01_gpio_demo 移植到 **TriCore GCC 13.4.1** 的工程，可直接用本仓库的 `tools/build.py` 编译出 `app.elf` / `app.hex`。

> ⚠️ **重要限制（先看）**：
> - **编译**：已适配并实测通过（见下）。
> - **烧录/调试**：VS Code 扩展 **AURIX Debugger 1.2.1 不支持 TC26x**（它只支持 `TC33x/TC33xEXT/TC35x/TC36x/TC37x/TC37xEXT/TC38x/TC39x`），所以本工程**没有** `.vscode/launch.json`；VS Code F5 / GUI 的“烧录运行/调试”按钮对 TC264 不可用。TC264 的下载/调试请使用 **ADS（AURIX Development Studio）** 或其它支持 TC26x 的调试器/工具。
> - 未在真实 TC264 板子上验证（本机无探头/无 TC264 板）。

## 目录

```text
MyTc264App/
├─ .vscode/tasks.json        # Ctrl+Shift+B -> python tools/build.py
├─ debug/my_board.cfg        # 备用板级脚本（当前无调试配置）
├─ user/                     # 逐飞 E01 例程（cpu0_main.c / cpu1_main.c / isr.c）
├─ code/                     # 自己的 .c 放这里
├─ libraries/                # 逐飞 zf_* + iLLD TC26B
├─ tools/
│  ├─ build.py               # 编译/链接/生成 HEX（-mcpu=tc26xx）
│  ├─ include.rsp            # 由原 ADS .cproject 转换的头文件路径
│  └─ illd_sources.txt       # 选中编译的 iLLD 源文件（105 个）
├─ TC264_Library.ld          # GNU ld 链接脚本（按 Lcf_Tasking_Tricore_Tc.lsl 改写）
├─ trapvec.S                 # CPU0/1 trap 向量表（各 0x100 字节清零）
├─ Lcf_Tasking_Tricore_Tc.lsl # 原 ADS 链接脚本（参考用）
└─ build/                    # app.elf / app.hex / app.map / obj / tmp
```

## 怎么编译

1. VS Code 打开本文件夹，按 **Ctrl+Shift+B**；或终端执行：

```powershell
python tools\build.py          # 增量编译
python tools\build.py clean    # 清理 build\obj 后全量编译
```

2. 实测结果（2026-12-23，本机 TriCore GCC 13.4.1）：

```text
   text    data     bss     dec     hex filename
  57826    1808    1824   61458    f012 build\app.elf
OK: build\app.elf (2151824 bytes), build\app.hex (167856 bytes)   # ELF 大小随工程路径/调试信息有几十字节差异，HEX 固定 167856 字节
```

- 编译器参数：`-mcpu=tc26xx -O2 -g -ffunction-sections -D__CPU__=tc26xb -D__HIGHTEC__ -Wno-unknown-pragmas @tools/include.rsp`
  - `-mcpu=tc26xx` 会选用工具链自带的 `tc161` multilib（TC1.6.1 架构，宏 `__TC161__`、`__TRICORE_CORE__=0x161`）。
  - 注意与 TC377 不同：TC377 用 `-mtc162`；TC264 用 `-mcpu=tc26xx`。
- 编译临时目录固定为 `build/tmp`（`TMP/TEMP/TMPDIR`），不依赖系统 Temp 权限。
- 可用 GUI 的“浏览/自动检测”把工程切到 `projects\MyTc264App` 后点“编译”；GUI 的烧录/调试按钮不适用于 TC264。

## 从 ADS/TASKING 移植到 GCC 的改动

1. **`TC264_Library.ld`**（按原 `Lcf_Tasking_Tricore_Tc.lsl` 改写）：
   - `.bmhd_0` 在 0x80000000，复位入口 `.start` 在 **0x80000020**（`_START`，BMHD STADBM 指向这里）；
   - `.bmhd_1` 在 0x80020000；
   - trap 表：CPU0 @ 0x80000100、CPU1 @ 0x800F6000（各 0x100 字节，`trapvec.S` 清零）；
   - 中断向量表：**CPU0/CPU1 共用** `0x800F4000`（`__INTTAB_CPU0 = __INTTAB_CPU1 = 0x800F4000`），256 个槽 × 32 字节，`.intvec_tc0_<prio>` 精确落位（E01 全部是 `IFX_INTERRUPT(..., 0, prio)`）；
   - 代码/只读数据从 0x80020020 起放在 PFlash0，避开 BMHD_1 和向量表；
   - `.data/.bss` 放在 **DSRAM1（0x60000000，120K）**，与原 LSL 默认宿主 CPU1 一致，`.data` LMA 在 PFlash0；由 `Ifx_C_Init` 的 `__clear_table/__copy_table` 完成搬运/清零；
   - CPU0 栈/CSA 在 DSRAM0 顶部（72K：USTACK 2K @0x7000EE00、ISTACK 1K @0x7000F700、CSA 8K @0x7000FC00）；CPU1 在 DSRAM1 顶部（120K：USTACK 2K @0x6001AE00、ISTACK 1K @0x6001B700、CSA 8K @0x6001BC00）；heap 2K @0x6001A600；
   - 符号 `__A0_MEM`=0x60008000、`__A1_MEM/__A8_MEM`=0x80028000、`__A9_MEM`=0，满足 iLLD CStart0/1 启动时对 SDA 基址寄存器的初始化。
2. **TASKING pragma 隔离**：`user/cpu0_main.c`、`user/cpu1_main.c`、`libraries/zf_driver/zf_driver_dma.c` 里的 `#pragma section all ...` 用 `#ifdef __TASKING__ ... #endif` 包起来；GCC 下变量统一落 `.data/.bss`（DSRAM1）。原 `cpu0_main.c` 的 `cpu0_dsram` 段因此合并到 DSRAM0 之外（CPU0 经 SRI 访问 DSRAM1，功能可用但访问延迟略高；如需严格放 DSRAM0 可再扩展链接脚本）。
3. **中断配置**：TC264 的 `user/isr_config.h` 不含三元 `VECTAB_NUM` 宏，`isr.c` 里直接写 `IFX_INTERRUPT(name, 0, prio)`，GCC 的 `IFX_INTERRUPT` 可直接生成 `.intvec_tc0_<prio>` 桩代码，无需改宏。
4. **启动**：直接使用 iLLD 自带的 `IfxCpu_CStart0.c` / `IfxCpu_CStart1.c`（GNU 分支），`_START` → `_Core0_start` → 初始化时钟/C 运行时 → `IfxCpu_startCore(CPU1, &_Core1_start)` → `core0_main` / `core1_main`。

## 未验证项 / 注意

- 未上板验证：时钟/PLL、Flash 启动（BMHD_0/BMHD_1 在 PFlash 里会随 HEX 一起烧写）、双核启动、LED/按键、中断都只验证到编译与 ELF/HEX 布局；
- `zf_device_config.a` 是 TASKING 归档，GCC 未链接；E01 不需要；
- AURIX Debugger 暂不支持 TC26x，所以不要按 TC377 那样在 `launch.json` 写 `device`；等扩展支持后再补 `device: "TC26x"` 的调试配置；
- 若以后要适配其它型号（TC33x/TC35x/TC36x/TC38x/TC39x），按同样套路：找对应逐飞库 → 逐文件编译普查 → 隔离 TASKING pragma/宏 → 按 LSL 写 GNU ld 脚本（复位/BMHD/向量表/DSRAM 栈与 CSA）→ 用对应 CPU 参数编译链接。
