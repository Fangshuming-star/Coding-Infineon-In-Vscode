# 仓库文件清单与上传/维护说明

本文档说明本仓库**每个目录和关键文件的作用**、**哪些东西故意没有放进仓库**、**部署时的自动识别规则**、**当前验证状态**，以及**再次上传前的检查清单**。日常使用请看根目录 [README.md](../README.md) 和 [gui/README.md](../gui/README.md)。

## 1. 仓库定位与支持范围

本仓库用于在 Windows 上**不安装 ADS**，用 **VS Code + TriCore GCC 13.4.1 + Infineon DAS/TAS + AURIX Debugger 扩展 + Python 图形界面** 开发和编译逐飞（Seekfree）TC377 工程。

| 工程 | 芯片 | GCC 编译 | AURIX Debugger 烧录/调试 | 状态 |
|---|---|---|---|---|
| `projects/MyTc377App` | TC377 / TC37x | ✅ 已验证 | ✅ 扩展 `device` 支持（本机无探头，未上板） | 主工程，部署默认自检/默认打开 |
| `projects/MyTc264App` | TC264 / TC26xB | ✅ 已验证 | ❌ 扩展不支持 TC26x | 仅编译工程；烧录/调试需 ADS 或其它支持 TC26x 的工具 |
| 其它 TC33x/TC35x/TC36x/TC38x/TC39x | 对应芯片 | 需自行移植对应逐飞库/iLLD | ✅ 扩展 `device` 支持（需匹配工程） | 仓库未包含库；移植套路见 README 3.14 |

## 2. 根目录文件

| 文件/目录 | 作用 |
|---|---|
| `README.md` | **唯一总入口**：第 1 部分给 AI 的部署提示词；第 2 部分 AI 部署操作手册；第 3 部分用户使用手册（含 GUI、串口、FAQ、GCC 适配、TC264/多芯片说明） |
| `CHANGELOG.md` | 版本变更记录（1.0.0 → 1.0.1 → 1.0.2） |
| `docs/FILES.md` | 本文件：文件清单、自动识别规则、验证状态、上传前检查清单 |
| `.gitignore` | 忽略 `projects/*/build/`、`DAS/`、工具链目录、安装包、`deploy_state.json` 等生成/受限文件 |
| `deploy/deploy.py` | 一键部署脚本（纯标准库 Python）：校验 ASCII 目标路径、复制工程/GUI/文档、安装/复用 DAS、下载并解压 TriCore GCC、写用户 PATH、安装 VS Code 扩展、编译两个示例工程自检并写 `deploy_state.json` |
| `gui/` | 图形界面：`infineon_gui.py`、`run_gui.bat`、`requirements-gui.txt`、`README.md`（详细使用说明） |
| `projects/MyTc377App/` | TC377 示例工程（逐飞 E01_gpio_demo + iLLD TC37A，GCC 适配，含调试配置） |
| `projects/MyTc264App/` | TC264(TC26xB) 示例工程（逐飞 E01_gpio_demo + iLLD TC26B，仅 GCC 编译适配，无调试配置） |

## 3. `projects/MyTc377App/`（TC377，主工程）

| 路径 | 作用 |
|---|---|
| `.vscode/launch.json` | AURIX Debugger 调试/烧录配置：`type: aurixdbg`、`device: TC37x`、`symbolFiles: build/app.elf`、`flashFiles: build/app.hex`、`configFiles: debug/my_board.cfg`、`stopOnEntry: true` |
| `.vscode/tasks.json` | VS Code 任务：`Build TC377 (Seekfree + iLLD)` → `python tools/build.py`（Ctrl+Shift+B） |
| `debug/my_board.cfg` | 板级脚本（DAP 时钟、SBC 看门狗、外设挂起等，供调试器加载） |
| `user/` | 逐飞 E01 例程与启动/中断配置：`cpu0_main.c`、`cpu1_main.c`、`cpu2_main.c`、`isr.c`、`isr.h`、`isr_config.h` 等；TASKING pragma 已用 `#ifdef __TASKING__` 隔离 |
| `code/` | 用户自己的 `.c` 放这里（`tools/build.py` 编译 `code/*.c`） |
| `libraries/zf_common`、`zf_components`、`zf_device`、`zf_driver` | 逐飞 TC377 开源库（GPL3，源文件保留原声明与注释） |
| `libraries/infineon_libraries/` | 英飞凌 iLLD（TC37A）、Sfr 寄存器头文件、Configurations、Service（Boost/Infineon 许可） |
| `libraries/doc/` | 逐飞库版本与 GPL3 许可说明（`GPL3_permission_statement.txt`、`version.txt`） |
| `tools/build.py` | 编译/链接/生成 HEX：`-mtc162 -D__CPU__=tc37x -D__HIGHTEC__`，临时目录固定 `build/tmp`，自动查找工具链，找不到给中文错误 |
| `tools/include.rsp` | 头文件搜索路径（由原 ADS `.cproject` 转换，相对路径） |
| `tools/illd_sources.txt` | 参与编译的 iLLD 源文件清单（116 个） |
| `TC377_Library.ld` | GNU ld 链接脚本（按原 `Lcf_Tasking_Tricore_Tc.lsl` 改写：BMHD/复位/向量表/DSRAM 栈与 CSA/C 初始化表） |
| `trapvec.S` | CPU0/1/2 trap 向量表（各 0x100 字节清零） |
| `README.md` | TC377 工程说明（引脚、编译、移植改动、未验证项） |
| `build/` | **不入库**：编译产物 `app.elf`、`app.hex`、`app.map`、`obj/`、`tmp/` |

## 4. `projects/MyTc264App/`（TC264 / TC26xB，仅编译）

| 路径 | 作用 |
|---|---|
| `.vscode/tasks.json` | VS Code 任务：`python tools/build.py`（Ctrl+Shift+B）；**故意没有 `launch.json`**（AURIX Debugger 不支持 TC26x） |
| `debug/my_board.cfg` | 备用板级脚本占位（当前无调试配置） |
| `user/` | 逐飞 TC264 E01 例程：`cpu0_main.c`、`cpu1_main.c`、`isr.c`、`isr.h`、`isr_config.h` 等（双核，无 cpu2）；pragma 已隔离 |
| `code/` | 用户自己的 `.c` 放这里 |
| `libraries/zf_*`、`libraries/infineon_libraries/` | 逐飞 TC264 库 + iLLD TC26B、Sfr/TC26B |
| `libraries/doc/` | 逐飞库版本与 GPL3 许可说明 |
| `tools/build.py` | 编译/链接：`-mcpu=tc26xx -D__CPU__=tc26xb -D__HIGHTEC__`（`tc161` multilib），临时目录 `build/tmp` |
| `tools/include.rsp`、`tools/illd_sources.txt` | 70 个头文件目录、105 个 iLLD 源文件（由原 ADS `.cproject` 排除项转换） |
| `TC264_Library.ld` | TC264 GNU ld 链接脚本：BMHD_0 `0x80000000`、复位 `.start` `0x80000020`、BMHD_1 `0x80020000`、trap `0x80000100/0x800F6000`、共享中断向量表 `0x800F4000`、`.data/.bss` 在 DSRAM1 `0x60000000`、CPU0/CPU1 栈与 CSA 等 |
| `trapvec.S` | CPU0/1 trap 向量表（各 0x100 字节清零） |
| `Lcf_Tasking_Tricore_Tc.lsl` | 原 ADS 链接脚本，仅供对照参考 |
| `README.md` | TC264 工程说明、移植改动、限制（仅编译） |
| `build/` | **不入库**：编译产物 |

## 5. `gui/` 与 `deploy/`

| 路径 | 作用 |
|---|---|
| `gui/infineon_gui.py` | tkinter 单文件 GUI + CLI：工程选择/自动检测、环境自动识别（工具链/DAS/hub/扩展/探头）、编译/清理、烧录/复位/暂停/继续/单步/关闭会话（经 `aurix-hub` REST）、串口监视器（自动识别端口、1.5 秒刷新、线程安全）、响应式高 DPI 布局；支持 `--check --build --clean --flash --halt --reset --resume --step --close-session --open-vscode --project --device` |
| `gui/README.md` | GUI 详细说明：界面分区、每个按钮、芯片联动、环境/工程/串口自动识别、CLI、临时目录、FAQ |
| `gui/run_gui.bat` | 双击启动 GUI（调用 PATH 中 python） |
| `gui/requirements-gui.txt` | 可选依赖 `pyserial>=3.5`（仅串口监视器需要） |
| `deploy/deploy.py` | 一键部署：`--target`、`--das-installer`、`--no-vscode`、`--skip-build`、`--skip-path`；缺 DAS 退出码 2；支持 `TAS_INSTALL_DIR`/注册表/默认目录复用 DAS；写 `deploy_state.json`（含 `target`、`das_dir`、`toolchain_version`、`build`、`build_tc264` 等） |
| `deploy/das_install.log` | 部署时由 DAS 安装器生成（不入库） |

## 6. 故意不放入仓库的内容

| 内容 | 原因 / 获取方式 |
|---|---|
| `TAS_V8_5_0_SETUP.exe`（Infineon TAS/DAS） | Infineon 闭源免费软件，按 README 2.4 从官方页面下载（需 myInfineon 账号），或放到 `<TARGET>`/`Downloads` 后重跑 `deploy.py` |
| `tricore-gcc-13.4.1/` 解压目录与 489MB zip | 体积过大；`deploy.py` 从 RT-Thread/toolchains-ci v1.12 自动下载并解压，也支持手动放到 `<TARGET>` |
| `projects/*/build/`（`app.elf`、`app.hex`、`app.map`、`obj/`、`tmp/`） | 每次编译可重新生成；`.gitignore` 已忽略 |
| 本机 `deploy_state.json`、`DAS/` | 因机器而异的安装状态/闭源目录；`.gitignore` 已忽略 |
| 用户本机临时文件、探测报告、截图等 | 不属于对外交付物 |
| `zf_device_config.a` | 逐飞原 ADS 工程带的 TASKING 静态库；仓库保留原文件以便对照，但 GCC **不链接**，E01 例程不需要；用到摄像头等设备需重新用 GCC 编译/替换 |

## 7. 自动识别与去个人化

- **没有个人路径**：仓库内示例统一使用 `<TARGET>`、`D:\AURIX_VSCode`、`C:\Users\<用户名>` 等占位符；脚本从自身位置推导仓库/工程/GUI 路径，`--target` 省略时默认用仓库所在目录。
- **目标路径**：`deploy.py` 拒绝非 ASCII/中文路径；目标非空时只复制到子目录/保留已有文件。
- **工具链**：`build.py`/GUI 按 `TRICORE_GCC_BIN` → `deploy_state.json` → 仓库/父目录/当前目录/上级的 `tricore-gcc-*\bin` → PATH（含继承的系统/用户 PATH）查找。
- **DAS**：`deploy.py` 与 GUI 支持 `TAS_INSTALL_DIR`、`deploy_state.json` 的 `das_dir`、仓库/父目录/当前目录下的 `DAS`、`Program Files` 的 `DAS64`/`Infineon\DAS`、PATH；判定标准是存在 `bin\tas_server.exe`。
- **工程**：GUI 优先 `--project` / 配置中的有效工程 / `projects/*` 中存在 `.vscode/launch.json` 的工程（`MyTc377App` 优先），`MyTc264App` 排在后面；旧机器保存的无效路径不会阻塞自动检测。
- **串口**：自动列出 COM 口并按特征排序（USB/FTDI/CP210/CH340/CH343/STM32/Silicon Labs/CDC/ACM/UART/Infineon 优先，蓝牙靠后）；1.5 秒刷新；手动选择后不被新端口覆盖；断开自动取消并提示。
- **GUI 会话互斥**：GUI 打开 `infineon-gui` 会话带 `owner_pid`；与 VS Code F5 共用探头前先点“关闭会话”。

## 8. 当前验证状态（2026-12-23）

| 项 | 结果 |
|---|---|
| TC377 编译（`python tools/build.py clean`，坏 TEMP 也测过） | ✅ `text=69832 data=1800 bss=2632`，`app.elf≈2.59MB`（随路径/调试信息有几十字节差异），`app.hex=201783` 字节 |
| TC264 编译（同法，坏 TEMP 也测过） | ✅ `text=57826 data=1808 bss=1824`，`app.elf≈2.15MB`（随路径有几十字节差异），`app.hex=167856` 字节 |
| TC377 ELF/HEX 布局 | ✅ 复位 `.start` @0x80000000（BMHD=0xA0000000）、trap 表 0x80000100/0x80300000/0x80300100、中断向量表 0x802FE000/0x805FC000/0x805FE000、UCB BMHD @0xAF400000、`.data/.bss` 拷贝/清零表 |
| TC264 ELF/HEX 布局 | ✅ BMHD_0 @0x80000000、复位 @0x80000020、BMHD_1 @0x80020000、trap 0x80000100/0x800F6000、共享向量表 0x800F4000（`.intvec_tc0_31` @0x800F43E0）、`.text` @0x80020020、`.data/.bss` 在 DSRAM1、copy/clear 表 |
| GUI | ✅ 多尺寸高 DPI 布局探针（1000×660/1080×700/1146×760/1220×820）、串口伪端口/CRLF/线程安全、busy 防切换、`--check`/`--build`；真机烧录/串口未测（无硬件） |
| 部署脚本 | ✅ ASCII 路径拒绝、缺 DAS 退出码 2、默认 target=仓库根；**已在新 ASCII 临时目录完整重跑**（`--no-vscode --skip-path`，复用 `TAS_INSTALL_DIR` 的 DAS）：复制 `README.md`/`CHANGELOG.md`/`docs/`/`gui/`/`deploy/`/`projects/`，解压工具链，TC377 编译 88.1s、TC264 编译 53.6s，均成功，`deploy_state.json` 的 `build=true`、`build_tc264=true`、`das_dir` 正确，退出码 0 |
| 硬件 | ❌ 无 miniWiggler/DAP 探头、无 TC377/TC264 板：烧录、调试、串口收发、板级时钟/中断未实测 |

## 9. 再次上传前检查清单

1. `git status --short` 无未提交改动；`git diff --check` 无输出。
2. 全仓扫描个人路径/姓名/账号（排除 `.git`、`build`、`__pycache__`）：本机用户名目录、私人项目路径、真实姓名/邮箱等应为 **0 命中**（仓库 URL 中的仓库账号与通用占位示例如 `C:\Users\<用户名>`、`D:\AURIX_VSCode` 除外）。
3. `python -m py_compile deploy/deploy.py gui/infineon_gui.py projects/MyTc377App/tools/build.py projects/MyTc264App/tools/build.py` 通过。
4. 两个工程都能 clean 编译并与上表数字一致；确认 `projects/*/build/` 未被 `git add`。
5. 文档链接存在且一致：`README.md`、`gui/README.md`、`projects/MyTc377App/README.md`、`projects/MyTc264App/README.md`、`docs/FILES.md`、`CHANGELOG.md`；按钮名称与 GUI 实际文本一致。
6. 确认无闭源安装包/工具链二进制/大体积产物入库（`git ls-files` 检查）。
7. 在全新 ASCII 临时目录完整跑一次 `deploy.py --target <TEMP_ASCII>`（`--no-vscode --skip-path`，可用 `TAS_INSTALL_DIR` 复用本机 DAS），确认根目录复制了 `README.md`、`docs/`、`CHANGELOG.md`、`gui/`、`deploy/`、`projects/`，两个工程编译自检成功；测完删除临时目录。
8. 提交信息与目标分支确认（通常 `main`）；推送后用 `git ls-remote --heads origin main` 核对远端哈希等于本地 `HEAD`，并在 GitHub API/网页确认新提交与新增文件可见。
9. 推送权限按用户确认执行；若推送失败（鉴权/网络），保留本地提交并如实报告。

## 10. 后续更新时改哪里

- 新增/调整使用步骤、限制、FAQ → 根 `README.md` 第 3 部分对应小节 + 本文件第 8 节；
- GUI 界面/按钮/自动识别行为变化 → `gui/infineon_gui.py` + `gui/README.md` + `README.md` 第 3.8/3.9 节；
- 部署脚本行为变化 → `deploy/deploy.py` + `README.md` 第 2 部分；
- 新芯片工程 → `projects/<新工程>/`（`README.md`、`tools/build.py`、链接脚本、`.vscode/tasks.json`）+ `README.md` 3.14 + `docs/FILES.md` + 必要时 `deploy.py` 自检列表；
- 每个版本的变化 → `CHANGELOG.md`。
