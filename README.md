# Coding Infineon in VS Code

> **一句话**：把本仓库链接发给 AI（DeepSeek Harness / DSH 等），再告诉它一个**纯英文、不含中文的目标文件夹**，AI 读完本 README 就能把 Infineon AURIX TC3xx（以逐飞 TC377 为例）的 **VS Code + TriCore GCC + DAS + 图形界面工具** 部署好；部署完 AI 再按第 3 部分告诉用户怎么用。
>
> 仓库地址：<https://github.com/Fangshuming-star/Coding-Infineon-In-Vscode>
> 适用系统：Windows 10/11 x64；VS Code ≥ 1.79；需要 DAP miniWiggler（或兼容 DAP 探头）才能实际烧录/调试。
>
> **配套文档**：
> - [gui/README.md](gui/README.md)：图形界面（Infineon GUI）详细使用说明
> - [projects/MyTc377App/README.md](projects/MyTc377App/README.md)：TC377 工程说明（引脚、移植改动、验证项）
> - [projects/MyTc264App/README.md](projects/MyTc264App/README.md)：TC264 工程说明（仅编译；移植改动与限制）
> - [docs/FILES.md](docs/FILES.md)：仓库文件清单、自动识别规则、验证状态、再次上传前检查清单
> - [CHANGELOG.md](CHANGELOG.md)：版本更新记录
> 本仓库的示例工程针对 **逐飞 TC377 核心板 + TC377 开源库（GPL3）+ 英飞凌 iLLD** 移植到了 **TriCore GCC 13.4.1**；不使用 ADS。另附带一个 **TC264（TC26xB）编译工程** `projects/MyTc264App`（仅编译，见 3.14）。

---

## 目录

- [第 1 部分：给 AI 的部署任务（直接把这段交给 AI）](#第-1-部分给-ai-的部署任务直接把这段交给-ai)
- [第 2 部分：AI 部署操作手册](#第-2-部分ai-部署操作手册)
  - [2.1 开工前必须确认的事](#21-开工前必须确认的事)
  - [2.2 获取仓库到目标文件夹](#22-获取仓库到目标文件夹)
  - [2.3 运行一键部署脚本](#23-运行一键部署脚本)
  - [2.4 缺少 DAS 安装包时怎么处理](#24-缺少-das-安装包时怎么处理)
  - [2.5 验证部署是否成功](#25-验证部署是否成功)
  - [2.6 部署完成后必须告诉用户什么](#26-部署完成后必须告诉用户什么)
  - [2.7 部署常见问题](#27-部署常见问题)
- [第 3 部分：用户使用手册](#第-3-部分用户使用手册)
  - [3.1 部署后的目录结构](#31-部署后的目录结构)
  - [3.2 快速开始（3 分钟版）](#32-快速开始3-分钟版)
  - [3.3 怎么创建工程 / 修改工程 / 加自己的代码](#33-怎么创建工程--修改工程--加自己的代码)
  - [3.4 怎么选择芯片型号](#34-怎么选择芯片型号)
  - [3.5 怎么编译代码](#35-怎么编译代码)
  - [3.6 怎么下载（烧录）代码](#36-怎么下载烧录代码)
  - [3.7 怎么调试代码](#37-怎么调试代码)
  - [3.8 图形界面（Infineon GUI）怎么用](#38-图形界面infineon-gui怎么用)
  - [3.9 串口调试 / 串口监视器](#39-串口调试--串口监视器)
  - [3.10 常用按键 / 命令速查表](#310-常用按键--命令速查表)
  - [3.11 常见问题排查（FAQ）](#311-常见问题排查faq)
  - [3.12 本仓库对逐飞库做了哪些 GCC 适配](#312-本仓库对逐飞库做了哪些-gcc-适配)
  - [3.13 限制、未验证项与许可](#313-限制未验证项与许可)
  - [3.14 其他 TC 芯片适配（TC264 等）](#314-其他-tc-芯片适配tc264-等)

---

# 第 1 部分：给 AI 的部署任务（直接把这段交给 AI）

> **用户操作方式**：把下面这段提示词复制给 AI，同时把仓库链接和你的目标文件夹填进去。
>
> ```text
> 请帮我部署 Infineon AURIX（TC377 + TC264）的 VS Code 开发环境。
> 仓库地址：https://github.com/Fangshuming-star/Coding-Infineon-In-Vscode
> 部署目标文件夹：D:\AURIX_VSCode   （← 换成你的纯英文、不含中文的路径）
>
> 请先完整阅读仓库里的 README.md，以及 gui/README.md、projects/MyTc264App/README.md、docs/FILES.md 中与图形界面和 TC264 相关的说明，然后严格按照“第 2 部分：AI 部署操作手册”执行：
> 1. 检查目标路径必须纯英文、不含中文；
> 2. 把仓库获取到目标文件夹（推荐直接部署在目标文件夹；如果目标文件夹已有其他文件，就放到其子目录后按 README 运行 deploy.py --target）；
> 3. 运行 python deploy/deploy.py --target "<目标文件夹>" 完成安装（脚本会自检编译 MyTc377App 和 MyTc264App 两个工程）；
> 4. 如果缺少 DAS 安装包，按 README 第 2.4 节告诉我下载后放到哪里，再继续；
> 5. 按 README 第 2.5 节验证工具链、扩展、GUI 检查以及 TC377/TC264 两个工程的编译；
> 6. 部署完成后，按 README 第 2.6 节和第 3 部分“用户使用手册”，用中文告诉我怎么打开工程、编译、下载（烧录）、调试、切换芯片以及使用图形界面；说明 MyTc377App（TC377，可编译+扩展烧录调试）与 MyTc264App（TC264，仅编译；AURIX Debugger 不支持 TC26x）的区别；把 gui/README.md 和 docs/FILES.md 的位置告诉我；并明确告诉我哪些东西因为当前没有探头/板子而还没法验证。
> 注意：不要覆盖我目标文件夹里已有的文件；安装 DAS 需要管理员权限时请提示我确认。
> ```

---

# 第 2 部分：AI 部署操作手册

> 目标：在一台 Windows 10/11 x64 机器上，把环境装到用户指定的**纯英文路径** `<TARGET>`（例如 `D:\AURIX_VSCode`），装好后用户可以直接用 VS Code 或图形界面编译、烧录、调试。

## 2.1 开工前必须确认的事

1. **目标路径必须纯英文、不含中文字符**（最好也没有空格）。
   - 用户给的路径若含中文（例如 `D:\新建文件夹\单片机`），先请用户改成一个纯英文路径再开始，例如 `D:\AURIX_VSCode`。
   - `deploy.py` 会再次检查并拒绝非 ASCII 路径。
   - 目标路径由用户提供；如果仓库本身就在目标目录，可以省略 `--target`，脚本默认使用**仓库所在目录**作为目标。脚本根据自身位置定位仓库、工程和 GUI 路径，从任意工作目录运行都可以。
2. **不要覆盖用户已有文件**。如果 `<TARGET>` 里已有其他文件，推荐把仓库放到 `<TARGET>\Coding-Infineon-In-Vscode`，然后用 `deploy.py --target <TARGET>` 把工程/GUI 复制到 `<TARGET>` 根下（脚本遇到已存在的 `projects`、`gui`、`DAS`、`tricore-gcc-13.4.1` 会保留，不覆盖）。
3. **系统要求**：
   - Windows 10/11 x64
   - Python 3.8+（`python --version` 可运行；GUI 用标准库 tkinter；串口监视器可选 `pyserial`）
   - VS Code（用于 F5 调试；没有 VS Code 也能装工具链和 GUI，但调试体验以 VS Code 为主）
   - 磁盘空余 ≥ 4 GB（工具链解压约占 1.82 GB，DAS 约 100 MB，工程约 25 MB）
   - 需要管理员权限来安装 DAS 驱动/服务（Windows UAC 弹窗点“是”）
   - 网络：下载 TriCore GCC（约 489 MB）、VS Code 扩展；DAS 安装包需要用户从 Infineon 网站下载（见 2.4）
4. **硬件前提（不影响部署，但影响烧录/调试验证）**：
   - 需要 DAP miniWiggler（或板载兼容 DAP 调试器）+ 目标板供电 + 正确 DAP 接线；
   - 没有探头时，软件安装、编译都能成功，只有烧录/连接会报 `TAS: no device connected`，属正常现象。**不要把这个报错当成部署失败。**

## 2.2 获取仓库到目标文件夹

**情况 A：目标文件夹不存在或为空（推荐）**

直接在目标路径克隆仓库（Git 可用时）：

```powershell
git clone https://github.com/Fangshuming-star/Coding-Infineon-In-Vscode "<TARGET>"
```

如果 Git 因网络/SSL 问题失败，用 Python 下载 zip 并解压（把 zip 内容直接放到 `<TARGET>`）：

```powershell
python -c "import urllib.request; urllib.request.urlretrieve('https://github.com/Fangshuming-star/Coding-Infineon-In-Vscode/archive/refs/heads/main.zip', r'<TARGET>\repo.zip')"
powershell -NoProfile -Command "Expand-Archive -Path '<TARGET>\repo.zip' -DestinationPath '<TARGET>\_tmp_repo' -Force"
```

解压后会得到 `<TARGET>\_tmp_repo\Coding-Infineon-In-Vscode-main\`，把它里面的 `projects`、`gui`、`deploy`、`README.md` 复制到 `<TARGET>`，或直接把该子目录当作仓库目录。更简单的做法：**把仓库放到 `<TARGET>\Coding-Infineon-In-Vscode`，再用 `deploy.py --target <TARGET>` 部署到 `<TARGET>`**（见情况 B）。

**情况 B：目标文件夹已有文件（或想把仓库放子目录）**

```powershell
git clone https://github.com/Fangshuming-star/Coding-Infineon-In-Vscode "<TARGET>\Coding-Infineon-In-Vscode"
```

（Git 不可用时，把 main.zip 下载解压，得到 `<TARGET>\Coding-Infineon-In-Vscode\deploy\deploy.py` 等文件即可。）

后续命令用 `python "<TARGET>\Coding-Infineon-In-Vscode\deploy\deploy.py" --target "<TARGET>"`。脚本会把 `projects`、`gui`、`deploy`、`README.md` 复制到 `<TARGET>` 根目录（若不存在），并在 `<TARGET>` 下安装 `DAS` 和 `tricore-gcc-13.4.1`。

## 2.3 运行一键部署脚本

在 PowerShell / DSH 终端中执行（假设仓库就在 `<TARGET>` 根目录）：

```powershell
cd "<TARGET>"
python deploy\deploy.py --target "<TARGET>"
```

如果仓库在子目录：

```powershell
python "<TARGET>\Coding-Infineon-In-Vscode\deploy\deploy.py" --target "<TARGET>"
```

如果仓库就在部署目标目录里（或者想让仓库所在目录作为部署目标），可以省略 `--target`：

```powershell
python deploy\deploy.py
```

脚本会从自身位置自动定位仓库目录、`projects/` 下的两个示例工程（`MyTc377App`、`MyTc264App`）和 `gui`，不依赖当前工作目录，也不包含任何个人路径。

脚本按顺序执行 6 步：

| 步骤 | 内容 | 产出 |
|---|---|---|
| 1/6 | 校验目标路径（拒绝非 ASCII），复制工程与 GUI | `<TARGET>\projects\MyTc377App`、`<TARGET>\projects\MyTc264App`、`<TARGET>\gui` |
| 2/6 | 安装 Infineon TAS/DAS 到 `<TARGET>\DAS`（自动查找 `TAS_V8_5_0_SETUP.exe`） | `<TARGET>\DAS\bin\tas_server.exe` |
| 3/6 | 下载并解压 TriCore GCC 13.4.1 到 `<TARGET>\tricore-gcc-13.4.1` | `tricore-elf-gcc.exe` |
| 4/6 | 把工具链 `bin`、`DAS\bin` 追加进**当前用户 PATH**（写 HKCU，不用 setx） | 重启终端/VS Code 后生效 |
| 5/6 | 通过 `code --install-extension fabtrie.aurix-debugger` 安装 VS Code 扩展 | VS Code 扩展目录 |
| 6/6 | 全量编译两个示例工程做自检（TC377 + TC264，首次约 2~3 分钟） | `projects\MyTc377App\build\app.*`、`projects\MyTc264App\build\app.*` |

可选参数：

```text
--target <路径>          部署目标文件夹（纯英文路径；省略时默认使用仓库所在目录）
--das-installer <路径>   指定 TAS/DAS 安装包（TAS_V8_5_0_SETUP.exe）
--no-vscode              不自动安装 VS Code 扩展（用户自行在扩展市场装）
--skip-build             跳过最后编译自检
--skip-path              不修改用户 PATH（高级/测试用）
```

**退出码含义**：

- `0`：全部完成（DAS、工具链、扩展、编译自检都 OK）。
- `2`：缺 DAS 安装包；工具链、工程、GUI 和编译已完成。按 2.4 下载安装包后重跑一次脚本即可。
- `1`：出错（如路径含中文、下载失败、编译失败），看输出末尾提示处理。

> **管理员权限提示**：第 2 步运行 Inno Setup 静默安装包需要管理员权限（可能弹 UAC，或静默失败并打印“未以管理员权限运行”）。如果安装失败，请让用户**右键“以管理员身份运行”终端**后重新执行；不要用未提权的终端反复重试。
>
> 如果脚本输出 `DAS 安装超过 600 秒未结束`，检查是否有 UAC 弹窗或安装窗口等待确认；关闭后重跑，脚本会跳过已完成的步骤。

## 2.4 缺少 DAS 安装包时怎么处理

Infineon TAS/DAS 是闭源免费软件，本仓库**不直接分发安装包**。部署脚本发现缺少安装包时会继续装好工具链、工程和 GUI，并打印：

```text
[需要用户操作] 还缺 TAS/DAS 安装包 ...
```

处理方式：

1. 让用户用浏览器打开 Infineon 软件页面（免费注册/登录 myInfineon 账号后下载 Windows 版）：
   <https://softwaretools.infineon.com/tools/com.ifx.tb.tool.infineontoolaccesssockettas>
   文件名为 `TAS_V8_5_0_SETUP.exe`（版本可能更新，脚本能识别 `TAS*_SETUP.exe` / `DAS*_SETUP.exe`，大小需 > 20 MB）。
2. 把安装包放到下面任一位置：
   - `<TARGET>\TAS_V8_5_0_SETUP.exe`
   - 用户 `下载` 文件夹（`%USERPROFILE%\Downloads\`）
3. 重新运行部署脚本（可加 `--das-installer "<完整路径>"` 直接指定）。
4. 脚本会检测到 `<TARGET>\DAS\bin\tas_server.exe` 已存在并跳过安装；若 DAS 已安装到别处（如 `C:\Program Files\DAS64` 或 `D:\AURIX_VSCode\DAS`），脚本也会通过环境变量 `TAS_INSTALL_DIR`、注册表或默认安装目录找到并复用，并把实际路径写入 `deploy_state.json` 的 `das_dir`（GUI/构建会自动读取）；仍建议放在 `<TARGET>\DAS`，便于统一管理。

验证 DAS：`<TARGET>\DAS\bin\tas_server.exe` 存在（若复用外部 DAS，则以 `deploy_state.json` 的 `das_dir` 或脚本输出的复用路径为准），新安装时安装日志 `<TARGET>\deploy\das_install.log` 末尾有 `Installation process succeeded.` / `Log closed.`。

## 2.5 验证部署是否成功

按顺序执行并检查：

```powershell
# 1) 工具链（新开终端，或在当前终端临时把 <TARGET>\tricore-gcc-13.4.1\bin 放到 PATH 最前）
tricore-elf-gcc --version
# 期望: tricore-elf-gcc.exe (tricore-gcc-toolchain) 13.4.1 ...

# 2) 环境 + 工程检查（GUI 的 CLI 模式，不弹窗）
python "<TARGET>\gui\infineon_gui.py" --check
# 期望: 编译器 / DAS/TAS / 调试服务 / VS Code 扩展 显示 [OK]；探头 [WARN]（没有探头正常）

# 3) 重新全量编译示例工程（可选，部署脚本已做过一次自检）
python "<TARGET>\projects\MyTc377App\tools\build.py" clean
# 期望末尾: OK: build\app.elf (...), build\app.hex (...)
# 参考大小: text=69832 data=1800 bss=2632；app.elf≈2.59MB，app.hex≈202KB

python "<TARGET>\projects\MyTc264App\tools\build.py" clean
# 期望末尾: OK: build\app.elf (...), build\app.hex (...)
# 参考大小: text=57826 data=1808 bss=1824；app.elf≈2.15MB，app.hex≈168KB
# 注意: TC264 仅编译，扩展不支持 TC26x，故不会生成 launch.json 调试配置

# 4) 检查产物
dir "<TARGET>\projects\MyTc377App\build"
dir "<TARGET>\projects\MyTc264App\build"
# 期望各有 app.elf、app.hex、app.map

# 5) 检查扩展
dir "$env:USERPROFILE\.vscode\extensions\fabtrie.aurix-debugger-*"

# 6) 图形界面/文档
# <TARGET>\gui\README.md、<TARGET>\docs\FILES.md、<TARGET>\CHANGELOG.md 应存在
```

**关于硬件验证**：

- 如果用户已插上 miniWiggler 并给目标板供电：`--check` 的“调试探头”会显示检测到设备；在 VS Code 里 F5 可以实测连接/烧录/调试。
- 如果没有探头：**只能验证到编译、扩展和 GUI 启动**，不要声称已经验证过烧录或调试。请如实告诉用户“软件侧已就绪，烧录/调试要等探头和板子到了再验证”。

## 2.6 部署完成后必须告诉用户什么

请用中文、按下面清单汇报（可直接改写成你的话，但不要漏项）：

1. **部署位置**：`<TARGET>`；主工程 `<TARGET>\projects\MyTc377App`（TC377），附加编译工程 `<TARGET>\projects\MyTc264App`（TC264）；工具链在 `<TARGET>\tricore-gcc-13.4.1`，DAS 在 `<TARGET>\DAS`（或复用的路径），图形界面在 `<TARGET>\gui\infineon_gui.py`，说明文档在 `<TARGET>\README.md`、`<TARGET>\gui\README.md`、`<TARGET>\docs\FILES.md`。
2. **验证结果**：两个工程编译是否通过（分别报 text/data/bss 数字：TC377 `69832/1800/2632`，TC264 `57826/1808/1824`）；哪些项 OK；如果没有探头，明确说明“烧录/调试尚未实测，F5 会报 `no device connected` 属正常”。
3. **怎么打开**：
   - 先**重启 VS Code / 新开终端**（让 PATH 生效）；
   - VS Code：文件 → 打开文件夹 → 选 `<TARGET>\projects\MyTc377App`（TC264 选 `<TARGET>\projects\MyTc264App`）；
   - 图形界面：双击 `<TARGET>\gui\run_gui.bat`（或 `python "<TARGET>\gui\infineon_gui.py"`）；GUI 用法详见 `<TARGET>\gui\README.md`。
4. **编译**：VS Code 里按 **Ctrl+Shift+B**，或点 GUI 的“编译”；输出在对应工程的 `build\app.elf`、`build\app.hex`、`build\app.map`。
5. **下载（烧录）**：**仅 TC377 工程**：插好 miniWiggler + 板子供电；VS Code 左侧运行和调试 → 选择 `AURIX Debug (TC377)` → **F5** 自动烧录；调试会话启动后顶部中间工具栏有 **Flash Target**（重新烧录）和 **Reset**。或者 GUI 点“烧录运行 / 烧录暂停”。**TC264 不支持该扩展烧录/调试**，需用 ADS 或其它支持 TC26x 的工具。
6. **调试**：VS Code 打断点、F5/F10/F11、变量/监视/调用堆栈/XPeripherals；GUI 提供烧录、复位、暂停、继续、单步、串口监视器（完整断点/变量调试用 VS Code）。
7. **芯片选择**：`launch.json` 的 `device` 或 GUI 的“调试芯片”下拉框，支持 `TC33x/TC33xEXT/TC35x/TC36x/TC37x/TC37xEXT/TC38x/TC39x`；**扩展不支持 TC26x**。当前仓库带 TC377 与 TC264 两个工程，其它芯片需要匹配的启动文件/链接脚本/库，移植套路见 README 3.14。
8. **改代码**：主程序 `user\cpu0_main.c`，新 `.c` 放 `code\`；详细说明见 `<TARGET>\README.md` 第 3 部分和 `<TARGET>\projects\<工程>\README.md`。
9. **注意事项**：
   - 没有探头不要反复按 F5，会报 `TAS: no device connected` 属正常；检查设备管理器/供电/接线；
   - 空白 TC377 芯片第一次从 Flash 启动需要写 BMHD（UCB 区）：`launch.json` 加 `"ucbWrite": true`，扩展里 Show UCBs → Compare with HEX 写入（有锁片风险，详见 README 3.6）；TC264 的 BMHD 在 PFlash 地址 0x80000000/0x80020000，随 HEX 成像（用 ADS 等工具烧录时注意包含）；
   - GUI 打开的调试会话和 VS Code F5 不能同时占用同一探头；用 VS Code 调试前先在 GUI 点“关闭会话”。

## 2.7 部署常见问题

| 现象 | 处理 |
|---|---|
| 目标路径报含中文 | 换纯英文路径，如 `D:\AURIX_VSCode`，不要在中文用户目录/中文文件夹内部署 |
| `TAS_V8_5_0_SETUP.exe` 找不到 | 按 2.4 让用户从 Infineon 页面下载，放到 `<TARGET>` 或 Downloads，然后重跑 `deploy.py` |
| DAS 安装失败/退出码非 0 | 管理员权限运行终端；检查 `<TARGET>\deploy\das_install.log`；UAC 弹窗要点“是” |
| GitHub/下载 TriCore GCC 失败 | 检查网络/代理；手动下载 `tricore-gcc-13.4.1-windows-x86_64.zip` 放到 `<TARGET>` 后重跑脚本（脚本会自动校验大小并解压） |
| `code` 命令找不到 | 正常，手动在 VS Code 扩展市场安装发布者 `fabtrie` 的 `AURIX Debugger`；或把 VS Code `bin` 目录加入 PATH 后重跑 |
| VS Code 重启后仍提示找不到 `tricore-elf-gcc` | 确认是**新开**的 VS Code/终端（PATH 修改后旧进程读不到）；用 `python gui/infineon_gui.py --check` 检查；重新登录 Windows |
| 编译自检失败 | 把完整错误发出来；先确认目标是纯英文无空格路径、GCC 能运行；不要用 ADS/TASKING 的工程文件直接编 |
| 没有探头但想验证 | 正常，只能编译 + 打开 GUI；烧录/调试等探头到了再测 |

---

# 第 3 部分：用户使用手册

## 3.1 部署后的目录结构

部署完成后 `<TARGET>`（例如 `D:\AURIX_VSCode`）大致如下：

```text
<TARGET>/
├─ README.md                         # 总说明（部署 + 使用手册）
├─ CHANGELOG.md                      # 版本更新记录
├─ docs/FILES.md                     # 仓库文件清单、自动识别规则、上传前检查清单
├─ projects/
│  ├─ MyTc377App/                    # TC377 主工程：编译 + 扩展烧录/调试（默认）
│  │  ├─ .vscode/launch.json         # 调试/烧录配置（device、ELF、HEX、cfg）
│  │  ├─ .vscode/tasks.json          # Ctrl+Shift+B -> python tools/build.py
│  │  ├─ debug/my_board.cfg          # 板级配置（DAP 时钟、SBC 看门狗、外设挂起）
│  │  ├─ user/                       # 逐飞 E01 例程：cpu0_main.c / cpu1_main.c / cpu2_main.c / isr.c
│  │  ├─ code/                       # 你自己的 .c 放这里
│  │  ├─ libraries/                  # 逐飞库 + iLLD（TC37A）
│  │  ├─ tools/build.py              # 编译 + 链接 + 生成 app.hex（-mtc162）
│  │  ├─ tools/include.rsp           # 头文件搜索路径
│  │  ├─ tools/illd_sources.txt      # 参与编译的 iLLD 源文件清单（116 个）
│  │  ├─ TC377_Library.ld            # GNU ld 链接脚本
│  │  ├─ trapvec.S                   # CPU0/1/2 trap 向量表
│  │  ├─ README.md                   # TC377 工程说明
│  │  └─ build/                      # 编译产物：app.elf / app.hex / app.map / obj/ / tmp/
│  └─ MyTc264App/                    # TC264(TC26xB) 工程：仅 GCC 编译（扩展不支持 TC26x 调试）
│     ├─ .vscode/tasks.json          # Ctrl+Shift+B -> python tools/build.py（无 launch.json）
│     ├─ debug/my_board.cfg          # 备用板级脚本占位
│     ├─ user/                       # 逐飞 TC264 E01 例程（双核：cpu0_main.c / cpu1_main.c / isr.c）
│     ├─ code/                       # 你自己的 .c 放这里
│     ├─ libraries/                  # 逐飞库 + iLLD（TC26B）
│     ├─ tools/build.py              # 编译 + 链接 + 生成 app.hex（-mcpu=tc26xx）
│     ├─ tools/include.rsp           # 头文件搜索路径（70 个目录）
│     ├─ tools/illd_sources.txt      # 参与编译的 iLLD 源文件清单（105 个）
│     ├─ TC264_Library.ld            # GNU ld 链接脚本（BMHD/复位/共享向量表/DSRAM1）
│     ├─ trapvec.S                   # CPU0/1 trap 向量表
│     ├─ Lcf_Tasking_Tricore_Tc.lsl  # 原 ADS 链接脚本（参考对照）
│     ├─ README.md                   # TC264 工程说明
│     └─ build/                      # 编译产物
├─ gui/
│  ├─ infineon_gui.py                # 图形化编译/烧录/复位/会话控制/串口监视器
│  ├─ run_gui.bat                    # 双击启动 GUI
│  ├─ README.md                      # 图形界面详细使用说明
│  └─ requirements-gui.txt           # 可选依赖：pyserial（仅串口监视器需要）
├─ deploy/
│  ├─ deploy.py                      # 一键部署脚本
│  └─ das_install.log                # DAS 安装日志（安装后生成）
├─ DAS/                              # 安装后的 Infineon TAS/DAS（tas_server.exe 等）
├─ tricore-gcc-13.4.1/               # 解压后的 TriCore GCC 工具链
├─ deploy_state.json                 # 部署结果记录（自动生成，含 target/das_dir 等）
└─ （可选）Coding-Infineon-In-Vscode/  # 如果仓库克隆在子目录里
```

> 工具链路径：`<TARGET>\tricore-gcc-13.4.1\bin\tricore-elf-gcc.exe`
> 编译参数按工程区分：**TC377 用 `-mtc162`**；**TC264 用 `-mcpu=tc26xx`**（选中工具链的 `tc161` multilib）。不要给 TC377 写 `-mcpu=tc37xx`（该 GCC 没有这个值，会报错）。

## 3.2 快速开始（3 分钟版）

1. **重启 VS Code / 新开终端**（让新的 PATH 生效）。
2. 打开 VS Code → **文件 → 打开文件夹** → 选择 `<TARGET>\projects\MyTc377App`。
3. 按 **Ctrl+Shift+B** 编译（任务 `Build TC377 (Seekfree + iLLD)`），看到 `OK: build\app.elf ...` 即成功。
4. 插上 miniWiggler、给板子上电、接好 DAP 排线。
5. 左侧 **运行和调试（Ctrl+Shift+D）** → 下拉选 **`AURIX Debug (TC377)`** → 按 **F5**：
   - 自动连接 → 烧录 `build\app.hex` → 停在入口（当前配置 `stopOnEntry: true`）；
   - 点顶部调试工具栏的“继续”运行程序，或按 F10 单步；
   - 工具栏上的 **Flash Target** 是重新烧录，**Reset** 是复位。
6. 不想用 VS Code 调试时：双击 `<TARGET>\gui\run_gui.bat`，用图形界面点“编译 / 烧录运行 / 暂停 / 继续 / 串口监视器”。
7. 想编译 TC264 示例：VS Code 打开 `<TARGET>\projects\MyTc264App` 按 **Ctrl+Shift+B**，或命令行 `python "<TARGET>\projects\MyTc264App\tools\build.py" clean`。注意 TC264 **只能编译**，不能用本扩展烧录/调试（见 3.14）。

> 现在没有探头的话：第 5 步会在连接时报 `Examination failed: TAS: no device connected`，属正常；先把第 3 步和 GUI 玩通，等探头到了再验证烧录。

## 3.3 怎么创建工程 / 修改工程 / 加自己的代码

### 3.3.1 VS Code 里没有“新建工程”向导

VS Code 本身只是一个编辑器；`AURIX Debugger` 扩展只负责**调试和烧录**，不负责生成工程和编译。所谓“工程”就是一个文件夹，里面放好源码、库、构建脚本和 `.vscode` 配置。

### 3.3.2 最省事：直接改现成的 `MyTc377App`

1. 在资源管理器里把 `<TARGET>\projects\MyTc377App` 复制一份并改个名字（例如 `projects\MyCar`），然后在 VS Code 里“打开文件夹”打开它。
2. 改主程序：编辑 `user\cpu0_main.c` 的 `core0_main()`：
   ```c
   int core0_main(void)
   {
       clock_init();          // 时钟初始化
       debug_init();          // 调试串口初始化（UART0，P14_0/P14_1，115200）
       /* 这里写你的初始化 */
       while (TRUE)
       {
           /* 这里写主循环 */
       }
   }
   ```
3. 新建自己的 `.c` 文件放到 `code\` 目录（`tools\build.py` 会自动编译 `code\*.c` 和 `user\*.c`）；头文件放 `code\` 或 `user\`，如果新建了独立目录需要把目录加进 `tools\include.rsp`（每行一条 `-I"目录"`）。
4. 改完按 **Ctrl+Shift+B** 编译。

### 3.3.3 逐飞 E01 点灯例程用了哪些引脚

`user\cpu0_main.c` 是逐飞 **E01_gpio_demo**（核心板 LED/按键/拨码开关）。它默认使用逐飞 TC377 核心板的引脚：

| 功能 | 宏 | 引脚（逐飞核心板） |
|---|---|---|
| LED1~LED4 | `LED1`~`LED4` | `P20_9`、`P20_8`、`P21_5`、`P21_4` |
| KEY1~KEY4 | `KEY1`~`KEY4` | `P20_6`、`P20_7`、`P11_2`、`P11_3` |
| SWITCH1/2 | `SWITCH1`、`SWITCH2` | `P33_11`、`P33_12` |

如果你的板子不是逐飞核心板，按原理图把 `user\cpu0_main.c` 顶部的 `#define LED1 ...` 改成你自己的引脚即可（可用引脚宏见 `libraries\zf_driver\zf_driver_gpio.h` / 逐飞文档）。

### 3.3.4 从零创建一个新工程（基于本模板）

1. 新建纯英文文件夹（例如 `<TARGET>\projects\MyNewApp`）。
2. 从 `projects\MyTc377App` 复制以下内容过去：
   - `.vscode\`、`debug\`、`tools\`、`libraries\`、`user\`、`code\`、`TC377_Library.ld`、`trapvec.S`
3. 修改 `user\cpu0_main.c` 和 `code\` 里的代码；按需改 `user\isr_config.h`、`libraries\zf_driver\zf_driver_uart.h` 等库配置。
4. VS Code 打开新文件夹，Ctrl+Shift+B 编译。如果工具链不在 PATH，先重启 VS Code 或检查 `PATH`。
5. 注意：`launch.json` 里的 `symbolFiles`/`flashFiles` 用的是 `${workspaceFolder}/build/app.elf` 和 `app.hex`，新工程只要编译产物同名即可直接用。

### 3.3.5 加/删参与编译的源文件

- `tools\build.py` 自动编译：
  - `code/*.c`
  - `user/*.c`
  - `libraries/zf_common/*.c`、`libraries/zf_components/*.c`、`libraries/zf_driver/*.c`、`libraries/zf_device/*.c`
  - `tools\illd_sources.txt` 里列出的 116 个 iLLD 源文件
  - `trapvec.S`
- 如果要用到某个当前被排除的 iLLD 模块，把对应 `.c` 路径追加到 `tools\illd_sources.txt`，并在 `tools\include.rsp` 里加上它的目录（`-I"libraries/..."`）。
- 链接时启用了 `--gc-sections`，未被用到的函数不会占 Flash；新增了设备驱动但未调用不会额外增大体积。

## 3.4 怎么选择芯片型号

### 3.4.1 在 VS Code 里选（`launch.json` 的 `device`）

打开 `projects\MyTc377App\.vscode\launch.json`，找到 `"device": "TC37x"`，改成目标芯片。`AURIX Debugger` 支持的值：

```text
TC33x、TC33xEXT、TC35x、TC36x、TC37x、TC37xEXT、TC38x、TC39x
```

> **TC264 不在上述列表里**：扩展不支持 TC26x/TC27x 等 TC2xx 芯片的调试烧录。本仓库的 `projects\MyTc264App` 只适配了 GCC 编译与链接，不能通过 VS Code F5 或 GUI 烧录/调试（详见 3.14）。

| 芯片系列 | `device` 值 | 说明 |
|---|---|---|
| TC377 / TC375 / TC37x 系列 | `TC37x`（示例工程默认） | 本仓库链接脚本/启动代码/逐飞库按 TC377 制作；扩展会按 JTAG ID 校验，不匹配会拒绝连接 |
| TC37x 扩展资源型号 | `TC37xEXT` | 仅调试配置可选；工程需要匹配的启动/链接脚本 |
| TC33x / TC35x / TC36x / TC38x / TC39x | 对应值 | 扩展支持调试，但**本示例工程不能直接用于这些芯片**（启动文件、外设寄存器、Flash/DSRAM 布局、链接脚本、逐飞库、编译参数都不同）；需要先换用对应芯片的 iLLD/逐飞库工程并用匹配的 GCC 架构参数（如 `-mtc162` 仅适用 TC1.6.2 系列） |

### 3.4.2 在图形界面里选

GUI 顶部 **“调试芯片 (launch.json 的 device)”** 下拉框选择后，会自动把 `.vscode\launch.json` 中 `type=aurixdbg` 配置的 `device` 改成新值（并给出提示：`MyTc377App` 按 TC377 制作；扩展不支持 TC26x，TC264 工程无调试配置）。

### 3.4.3 怎么确认连上的就是目标芯片

连接时调试器会读 JTAG ID 与 `device` 对比，不一致会报错拒绝连接。烧录前可在 VS Code 调试控制台输入 `monitor help` 查 Tcl 命令（如 `monitor targets` 等）。

## 3.5 怎么编译代码

### 3.5.1 VS Code 里编译（推荐）

- **Ctrl+Shift+B**（或菜单 **终端 → 运行生成任务**）→ 运行任务 `Build TC377 (Seekfree + iLLD)`。
- 等价于在工程目录执行：

```powershell
python tools\build.py
```

- 全量清理重建：

```powershell
python tools\build.py clean
```

- 首次全量：TC377 约 75~120 秒（175 个源文件），TC264 约 50~60 秒（162 个源文件）；之后只重编修改过的文件，通常几秒内完成链接。
- 成功输出（实测）：

```text
   text    data     bss     dec     hex filename
  69832    1800    2632   74264   12218 build\app.elf
OK: build\app.elf (2586284 bytes), build\app.hex (201783 bytes)
```

产物说明：

| 文件 | 用途 |
|---|---|
| `build\app.elf` | 带调试信息的 ELF，给 `symbolFiles` 用（断点/源码对应/查看变量） |
| `build\app.hex` | Intel HEX 烧录镜像，给 `flashFiles` 用 |
| `build\app.map` | 链接映射表，排查代码/数据放在哪个地址、大小多少 |

### 3.5.2 图形界面里编译

GUI 点 **“编译”** 对应普通编译；点 **“清理”** 会先删除 `build\obj` 再全量编译。日志显示在窗口下方。

### 3.5.3 编译选项要点

- 架构参数：**`-mtc162`**（TC377 是 TC1.6.2 架构；定义 `__TC162__`，链接 tc162 的 libgcc）。**不要用 `-mcpu=tc37xx`**。
- iLLD 需要 `-D__HIGHTEC__` 才会走它自带的 GNU 编译分支（`CompilerGnuc.*` / `Ifx_Ssw_CompilersGnuc.h`）；`-D__CPU__=tc37x`。
- `-g` 必须保留（否则不能源码级调试）。
- 不要加 `-fdata-sections`！会把全局变量拆成按变量名命名的段，导致启动代码的 `.data/.bss` 拷贝表漏掉它们（本仓库已经踩过这个坑，当前脚本未开启）。

## 3.6 怎么下载（烧录）代码

### 3.6.1 硬件准备

1. miniWiggler / DAP 调试器插入电脑 USB；
2. 目标板供电；
3. DAP 排线连接目标板的 DAP 接口（10-pin/14-pin 按板子定义）；
4. 设备管理器应出现 `Infineon DAS JDS Debug`（以及 `Infineon DAS JDS COM`），无黄色感叹号。没有的话：
   - 确认 DAS 已安装（`<TARGET>\DAS\bin\tas_server.exe` 存在）；
   - 运行 `<TARGET>\DAS\share\redistributable\VC_redist.x64.exe` / `x86.exe`；
   - 检查驱动文件 `<TARGET>\DAS\share\driver\ftdi`；
   - 换 USB 口/线。

### 3.6.2 方式 A：VS Code 按 F5 自动烧录（推荐）

`.vscode\launch.json` 当前配置：

```json
{
  "type": "aurixdbg",
  "request": "launch",
  "name": "AURIX Debug (TC377)",
  "device": "TC37x",
  "configFiles": ["debug/my_board.cfg"],
  "configCommands": ["attach_mode halt", "init"],
  "symbolFiles": ["${workspaceFolder}/build/app.elf"],
  "flashFiles": ["${workspaceFolder}/build/app.hex"],
  "enableFlashing": true,
  "stopOnEntry": true
}
```

操作：

1. 先编译（Ctrl+Shift+B），确保 `build\app.elf`、`build\app.hex` 是最新的；
2. 左侧 **运行和调试（Ctrl+Shift+D）**；
3. 顶部下拉框选 **`AURIX Debug (TC377)`**；
4. 按 **F5**（或点绿色三角）：
   - 扩展通过 `tas_server` 连接探头 → 烧录 `build\app.hex` → 复位；
   - `stopOnEntry: true` 时会**停在入口**；想烧完直接运行把它改成 `"stopOnEntry": false`。

### 3.6.3 方式 B：调试会话中重新烧录

调试会话建立后，VS Code 窗口**顶部中间**浮出调试工具栏（没有会话时没有这些按钮）：

| 按钮/图标 | 作用 |
|---|---|
| 绿色三角/继续 | 继续运行 |
| 暂停 | 暂停 |
| 单步跳过/进入/跳出 | F10 / F11 / Shift+F11 |
| 重启 | 重新启动调试 |
| 红色方块 | 停止调试 |
| **Flash Target**（显示器 + 向下箭头图标） | **重新烧录 `flashFiles`**（改完代码重新编译后点它） |
| **Reset** | 复位芯片（默认复位后运行） |

也可以在命令面板 `Ctrl+Shift+P` 输入 `AURIX Debugger` 找到 `Flash Target`、`Reset`、`Show UCBs` 等命令（需先有调试会话）。

### 3.6.4 方式 C：图形界面烧录

1. 双击 `<TARGET>\gui\run_gui.bat`；
2. 确认工程是 `<TARGET>\projects\MyTc377App`；
3. 点 **“烧录运行”**（烧录后运行）或 **“烧录暂停”**（烧录后停在入口）：
   - GUI 会自动启动 `aurix-hub` 调试服务、按 `launch.json` 读取 `device` / `debug\my_board.cfg` / `build\app.hex` / `build\app.elf`，通过 REST 接口打开会话并烧录；
   - 没有探头时日志会报 `TAS: no device connected` 并给出提示，属正常。
4. 也可以点 **“编译+烧录”** 一次完成编译+烧录（改完代码常用）。

### 3.6.5 空白芯片首次启动：BMHD / UCB 注意事项（重要）

- 本项目 `build\app.hex` 里包含 UCB 区的 BMHD（0xAF400000 起，来自 `libraries\infineon_libraries\Configurations\Ifx_Cfg_SswBmhd.c`），其中 `stad = 0xA0000000`，对应 PFlash 起始地址（非缓存别名）。
- **AURIX Debugger 的 Flash Target 不会自动烧写 HEX 里的 UCB 记录**（只烧 Flash）。如果芯片之前没有有效 BMHD，烧完可能完全不运行。
- 处理方法（有风险，操作前确认）：
  1. 在 `launch.json` 里临时加 `"ucbWrite": true`；
  2. 连接/启动调试会话后，`Ctrl+Shift+P` 执行 `AURIX Debugger: Show UCBs (User Configuration Blocks)`；
  3. 用 **Compare with HEX…** 对比 `build\app.hex` 的 BMHD，确认无误后按提示写入（会要求确认；写错 UCB 可能锁死芯片）；
  4. 写完后再断电重启/复位，观察程序是否运行；
  5. 完成后建议把 `"ucbWrite": true` 改回 `false` 或删除，避免误操作。
- 如果板子/芯片是别人已经烧过能正常启动的，或你只想验证调试连接，可以先不碰 UCB。

### 3.6.6 界面/板级常见配置（`debug\my_board.cfg`）

```tcl
# DAP 时钟（kHz）：默认 5000；miniWiggler V3 最大 30000；连接不稳时降低
# adapter speed 30000

# 板子带 NXP FS26 安全 SBC（看门狗/复位线）：取消注释，并把 fs26_sbc.cfg 放到 debug\ 目录
# set tc3xx_sbc fs26

# 暂停时挂起外设（避免看门狗/超时复位），按需追加
suspend add cores
# suspend add GTM off
# suspend add EVADC
```

- `fs26_sbc.cfg` 可从扩展仓库 `aurix-debugger/cfg/fs26_sbc.cfg` 或已安装扩展目录获取。
- 如果一暂停板子就复位，多半是外部看门狗/SBC：配置 `set tc3xx_sbc ...` 或 `suspend add ...`。
- 板子特殊初始化/时钟可在 `configCommands` 或 cfg 里用 Tcl 命令调整。

## 3.7 怎么调试代码

### 3.7.1 基本调试流程（VS Code）

1. 打开工程，Ctrl+Shift+B 编译；
2. 在 `user\cpu0_main.c` 的代码行号左边点一下打**红点断点**（如 `while (TRUE)` 循环里）；
3. 按 **F5** 开始 `AURIX Debug (TC377)`：连接 → 烧录 → 停在入口；
4. 按 **F5**（继续）运行，命中断点会停下；
5. 使用顶部工具栏：继续/暂停、单步跳过（F10）、单步进入（F11）、单步跳出（Shift+F11）、重启、停止；
6. 左侧 **运行和调试** 面板查看：
   - **变量 Variables**：局部/全局变量；
   - **监视 Watch** / **Live Watch**：表达式、运行中刷新（Live Watch 间隔可调）；
   - **调用堆栈 Call Stack**：三个内核（`tc37x.cpu0/cpu1/cpu2`）停在哪里；
   - **断点 Breakpoints**：管理/禁用/条件断点（如 `@0` 只停 CPU0，`counter>100` 条件）；
   - **XPeripherals**：按 `device` 加载的 TC37x 外设寄存器，可读可改；
   - **反汇编 Disassembly**：自动打开，可看汇编/指令单步；
   - **内存 Memory Inspector**：命令面板搜 `Memory Inspector: Show Memory Inspector`。
7. 调试控制台（Debug Console）可输入 `monitor help` 查看/执行 Tcl 调试命令（如 `monitor reset halt`、`monitor targets`）。
8. 改完代码：Ctrl+Shift+B 编译 → 会话中按 **Flash Target** 重新烧录 → 继续调试；或停止后重新 F5。

### 3.7.2 多核说明

- 默认三个 TriCore 内核一起 halt/resume/step（`launch.json` 里的 `configCommands` 或板级 cfg 控制）。
- 想每个核独立运行/单步：在 `debug\my_board.cfg` 或 `configCommands` 加 `ocds sync none` / `ocds step single`。
- 断点可只对某核生效：条件里写 `@0`、`@1`、`@2`（或右键断点选 Halt Only on Core…）。

### 3.7.3 用 GUI 做基础调试控制

GUI 适合日常“编译 → 烧录 → 复位/运行/暂停/单步/看串口”，**完整断点/变量/外设调试请用 VS Code**（两者共享同一套调试服务，但**同一探头不能同时开两个会话**；用 VS Code 前先点 GUI 的“关闭会话”）。

### 3.7.4 串口打印辅助调试

- 逐飞库默认 debug 串口：`UART_0`，TX=`P14_0`，RX=`P14_1`，波特率 **115200**（见 `libraries\zf_common\zf_common_debug.h`）。
- 在代码里用 `printf`/`debug_...` 输出；接 USB-TTL 到这两个引脚和 GND，用 GUI 的串口监视器或逐飞助手/任意串口助手查看。

## 3.8 图形界面（Infineon GUI）怎么用

> 详细的图形界面使用说明（每个按钮、自动识别规则、串口自动检测、CLI 参数、常见问题）见 [gui/README.md](gui/README.md)。
>
> GUI 会自动识别工程、工具链、DAS/TAS、VS Code 扩展、调试探头和串口端口；目标路径由用户提供或默认使用仓库所在目录，仓库内不包含任何个人路径。

启动方式：

- 双击 `<TARGET>\gui\run_gui.bat`；
- 或终端执行 `python "<TARGET>\gui\infineon_gui.py"`；
- 也可以从 VS Code 终端打开工程后运行 `python <TARGET>\gui\infineon_gui.py`。

界面区域：

1. **工程**：显示当前工程文件夹；启动时若保存的路径无效/不存在会自动搜索有效工程；可“浏览…”切换、“自动检测”、“应用”（或回车）、“打开 VS Code”。
2. **环境与目标芯片**：
   - “调试芯片”下拉框：选择 `TC33x`…`TC39x`，会自动写入 `.vscode\launch.json` 的 `device`；
   - 环境状态：左右两列显示编译器、DAS/TAS、调试服务 `aurix-hub`、VS Code 扩展、调试探头、Python，长文本自动换行；
   - “刷新环境”重新检测；自动识别规则见 [gui/README.md](gui/README.md) 第 5 节。
3. **操作按钮**：

| 按钮 | 作用 |
|---|---|
| 自动检测 | 自动搜索有效工程并保存到用户配置（`%APPDATA%\InfineonForCode\gui_config.json`） |
| 应用 | 应用手动输入的工程路径（回车同效） |
| 打开 VS Code | 用 VS Code 打开当前工程文件夹 |
| 刷新环境 | 重新自动识别编译器、DAS/TAS、调试服务、扩展、探头 |
| 编译 | 运行 `python tools/build.py` 增量编译（快捷键 Ctrl+Shift+B） |
| 清理 | 清理目标文件后全量编译（`build.py clean`，保留 `build/tmp`） |
| 编译+烧录 | 先编译，再烧录并复位运行 |
| 烧录运行 | 通过 `aurix-hub` 打开会话/烧录 `flashFiles`，复位后运行 |
| 烧录暂停 | 烧录后停在复位入口（可用于观察/单步/看寄存器） |
| 复位运行 / 复位暂停 | 对当前会话复位后运行 / 停在复位向量 |
| 暂停 / 继续 / 单步 | 暂停内核 / 继续运行 / 对暂停的内核单步一条指令 |
| 关闭会话 | 关闭 GUI 打开的会话（释放探头，供 VS Code 使用） |
| 串口监视器 | 打开串口监视器窗口：自动识别 COM 口（优先 USB 串口、蓝牙靠后）、每 1.5 秒刷新、可收发 |
| 操作（分组） | 以上按钮都在“操作”区；也可用命令面板/CLI 操作，详见 [gui/README.md](gui/README.md) |

4. **输出日志**：显示编译/烧录/调试服务的输出与错误；错误会用红色标出。
5. **底部状态栏**：当前任务进度、会话状态（会话是否 running、launch 阶段、各内核状态/PC）。

其他说明：

- GUI 通过 `aurix-hub`（默认 `http://127.0.0.1:3001`）操作；没装扩展时无法烧录/调试（会提示先安装 `AURIX Debugger`）。
- GUI 打开的会话带 `owner_pid`，GUI 退出时浏览器/系统会自动关闭会话；
- 串口监视器需要 `pyserial`（可选）：`pip install pyserial`（或 `pip install -r gui\requirements-gui.txt`）；没装只影响串口监视器，其他功能正常。
- 编译临时文件统一放在 `<工程>\build\tmp`（`build.py`、GUI 和 `deploy.py` 都会把 `TMP/TEMP/TMPDIR` 指向它），不依赖系统 Temp 目录权限；详见 [gui/README.md](gui/README.md) 第 9 节。
- GUI 也有命令行模式，适合脚本/AI 调用：
  ```powershell
  python gui\infineon_gui.py --check
  python gui\infineon_gui.py --build
  python gui\infineon_gui.py --build --clean
  python gui\infineon_gui.py --flash
  python gui\infineon_gui.py --flash --halt
  python gui\infineon_gui.py --reset run
  python gui\infineon_gui.py --halt / --resume / --step / --close-session
  python gui\infineon_gui.py --open-vscode
  ```
  可用 `--project <工程目录>`、`--device <芯片>` 覆盖默认值。

## 3.9 串口调试 / 串口监视器

- 接线：USB-TTL 的 RX 接板子 `P14_0`（UART0 TX），TX 接 `P14_1`（UART0 RX），GND 共地。若你的程序改了 debug 串口，按 `zf_common_debug.h` 里的 `DEBUG_UART_*` 定义接线/波特率。
- GUI：点“串口监视器”会自动列出 COM 口及描述并推荐 USB 串口（优先 USB/FTDI/CP210/CH340 等，蓝牙端口排后），每 1.5 秒自动刷新：未手动选择时新端口出现自动选中、手动选择后不被新端口覆盖，当前端口断开时取消选择并提示；也可点“自动识别端口”重新扫描，选择结果会记住。确认波特率 115200 后打开串口；收到的数据会滚动显示；底部可发送一行文本（自动加 `\r\n`）。
- 也可用逐飞助手、SSCOM、PuTTY 等串口工具。
- 使用串口监视器时不要同时用其他软件占用同一 COM 口。

## 3.10 常用按键 / 命令速查表

| 操作 | VS Code | GUI | 命令行 |
|---|---|---|---|
| 编译 | `Ctrl+Shift+B` | “编译” | `python tools\build.py` |
| 全量清理编译 | 任务/终端 | “清理” | `python tools\build.py clean` |
| 烧录并运行 | `F5`（`enableFlashing: true`） | “烧录运行”/“编译+烧录” | `python gui\infineon_gui.py --flash` |
| 烧录并暂停 | 改 `stopOnEntry` 后 F5 | “烧录暂停” | `python gui\infineon_gui.py --flash --halt` |
| 继续/暂停/单步 | 顶部调试工具栏（F5/F6/F10/F11） | “继续/暂停/单步” | `--resume` / `--halt` / `--step` |
| 复位 | 调试工具栏 Reset | “复位运行/复位暂停” | `--reset run` / `--reset halt` |
| 重新烧录 | 调试工具栏 **Flash Target** | “烧录运行/烧录暂停” | `--flash` |
| 断点/变量/外设/调用堆栈 | 运行和调试侧栏 + 编辑区红点 | （用 VS Code） | — |
| 环境检查 | — | “刷新环境” | `python gui\infineon_gui.py --check` |
| 关闭调试会话 | 停止按钮（Shift+F5） | “关闭会话” | `--close-session` |

## 3.11 常见问题排查（FAQ）

**Q1：按 F5 报 `Examination failed: TAS: no device connected (target not powered?)`？**
说明没有探头的连接或目标板没供电。检查：miniWiggler 是否插好、设备管理器是否有 `Infineon DAS JDS Debug`、板子是否上电、DAP 排线是否接好、芯片 BOOT/HWCFG 是否正常。没有探头时这属正常，不是软件坏了。

**Q2：连接时报 JTAG ID 不匹配？**
`launch.json` 的 `device` 必须与实际芯片一致（TC377 用 `TC37x`，不是 `TC377`）。

**Q3：编译提示找不到 `tricore-elf-gcc` 或 `python`？**
PATH 改了只对**新开**的终端/VS Code 生效：重启 VS Code；或在终端执行 `python gui\infineon_gui.py --check` 看工具链是否被找到；还不行重新登录 Windows。

**Q4：F5 后没有停/没运行/看不到 Flash Target 按钮？**
- `Flash Target`、`Reset` 只在调试会话成功建立后出现在顶部中间工具栏；
- 当前 `stopOnEntry: true` 会停在入口，需要点“继续”才跑；想烧完直接跑改成 `false`。

**Q5：烧录成功但 LED 不亮/程序不跑？**
- 确认代码跑的引脚和你的板子一致（E01 默认逐飞核心板 LED 引脚，见 3.3.3）；
- 用断点停在 `core0_main` 看程序有没有执行；
- 空白芯片首次启动需写 BMHD/UCB（见 3.6.5）；
- 检查 BOOT/HWCFG 引脚、供电、时钟配置。

**Q6：一按暂停/一复位板子就重启？**
外部看门狗/安全 SBC 在复位板子：在 `debug\my_board.cfg` 加 `set tc3xx_sbc fs26`（FS26）或挂起相关外设（`suspend add ...`），或降低 DAP 速度 `adapter speed 15000`。

**Q7：怎么创建工程？VS Code 里点哪里新建？**
VS Code 没有 AURIX 新建向导；复制 `projects\MyTc377App` 或新建文件夹放好文件后用“文件 → 打开文件夹”打开（见 3.3）。

**Q8：怎么选芯片？**
改 `.vscode\launch.json` 的 `device` 或在 GUI 下拉框选择；支持值见 3.4。注意 `MyTc377App` 只适配 TC377（TC37x），`MyTc264App` 只适配 TC264（TC26xB，仅编译）；其他芯片需匹配的启动/链接/库（见 3.14）。

**Q9：调试/下载按键在哪？**
- 编译：`Ctrl+Shift+B`（或 GUI “编译”）；
- 烧录/调试：左侧“运行和调试”（Ctrl+Shift+D）选 `AURIX Debug (TC377)` → F5；调试会话启动后顶部中间工具栏的 **Flash Target**（下载）和 **Reset**；
- 或 GUI 的“烧录运行/烧录暂停/复位/暂停/继续/单步”。

**Q10：GUI 点烧录后 VS Code 里 F5 报 busy/第二个会话被拒绝？**
同一探头只能有一个会话。先在 GUI 点“关闭会话”，再在 VS Code 里 F5；反过来也一样。

**Q11：串口监视器说没有 pyserial？**
执行 `pip install pyserial`（或 `pip install -r <TARGET>\gui\requirements-gui.txt`）后重新打开。

**Q12：`zf_device_config.a` 是什么？为什么没链接？**
原 ADS 工程链接的 TASKING 静态库，GCC 不能直接链接；E01 例程不需要它。用到摄像头等依赖它的设备时需要重新用 GCC 编译/找源码替代。

**Q13：GUI 或命令行编译报 `Cannot create temporary file in ...\Temp: Permission denied`？**
新版已把编译临时目录改到 `<工程>\build\tmp`：`build.py` 启动时设置 `TMP/TEMP/TMPDIR`，GUI 的编译按钮和 `deploy.py` 也会设置同样的环境变量，不再依赖系统 Temp 权限。如果仍失败，确认 `<工程>\build` 可写，或删除 `build\tmp` 后重试。

**Q14：GUI 环境区显示找不到编译器/DAS/扩展，或自动检测不到工程？**
GUI 会自动搜索仓库及其父目录、`deploy_state.json`、`TAS_INSTALL_DIR`、进程 PATH 和注册表 PATH，以及默认的 VS Code 扩展/aurix-hub 位置；也可以“刷新环境”或“自动检测”。详见 [gui/README.md](gui/README.md) 第 5、10 节。

## 3.12 本仓库对逐飞库做了哪些 GCC 适配

> 这里以 **TC377** 为主说明；**TC264（TC26xB）的适配**见 3.14 和 [projects/MyTc264App/README.md](projects/MyTc264App/README.md)。

原始逐飞 TC377 开源库是给 ADS（TASKING 编译器）的工程；为了用 TriCore GCC 13.4.1 编译，工程副本里做了这些改动（原始压缩包未改）：

1. **新增 `TC377_Library.ld`**：按原 `Lcf_Tasking_Tricore_Tc.lsl` 改写：
   - `.start` 在 PFlash0 基址 0x80000000（CPU 复位从非缓存别名 0xA0000000 取指，对应 BMHD `stad=0xA0000000`）；
   - `.start_cpu1`=0x80300200、`.start_cpu2`=0x80300220；`__START1/2`=0xA0300200/0xA0300220；
   - trap 表：0x80000100、0x80300000、0x80300100；
   - 中断向量表：0x802FE000（CPU0）、0x805FC000（CPU1）、0x805FE000（CPU2），256 槽 × 32 字节，`.intvec_tc*_<prio>` 精确落位；
   - CPU0/1 DSRAM 顶部预留 2K USTACK、1K ISTACK、8K CSA；CPU2 在 96K DSRAM2 顶部同布局；
   - 生成 GNU 启动 `Ifx_Ssw_C_Init` 需要的 `__clear_table`/`__copy_table`（清 `.bss`、把 `.data` 从 PFlash 拷到 DSRAM0）；
   - BMHD 段放到 UCB 0xAF400000 起（orig/copy 各 4 个）。
2. **新增 `trapvec.S`**：CPU0/1/2 trap 向量表各 0x100 字节填 0。
3. **TASKING pragma 隔离**：`user/cpu0_main.c`、`cpu1_main.c`、`cpu2_main.c`、`libraries/zf_driver/zf_driver_dma.c` 里的 `#pragma section ...` 用 `#ifdef __TASKING__` 包起来（GCC 不认）；变量改由链接脚本统一放入 DSRAM0（原 CPU1/2 的 `cpuX_dsram` 段合并到 DSRAM0，跨核可通过 SRI 访问）。
4. **`user/isr_config.h`**：`*_INT_VECTAB_NUM` 原为三元表达式，GCC 的 `IFX_INTERRUPT` 内联汇编无法字符串化，已改为数字 `0`（当前中断服务提供者均为 CPU0/DMA，向量表 0）。若以后把 `*_INT_SERVICE` 改为 `IfxSrc_Tos_cpu1/cpu2`，需同时把对应 `*_INT_VECTAB_NUM` 改为 `1/2`。
5. **编译参数**：`-mtc162 -D__CPU__=tc37x -D__HIGHTEC__`，让 iLLD 走 GNU 分支；不启用 `-fdata-sections`。
6. 已编译源文件：175 个（逐飞 user/zf_* + 116 个 iLLD 源文件 + trapvec），链接后 `text=69832, data=1800, bss=2632`。

## 3.13 限制、未验证项与许可

- **硬件未验证**：本仓库的编译、ELF/HEX 布局、启动表等已在本机验证，但**没有在真实 TC377/TC264 板子上跑过**（本机无 miniWiggler/无板）；首次上板请从“停在 `core0_main` 入口 → 单步过 `clock_init` → 继续运行看 LED”开始验证。
- **芯片范围**：仓库带 `MyTc377App`（TC377/TC37x，编译+扩展烧录调试）与 `MyTc264App`（TC264/TC26xB，**仅编译**）；**AURIX Debugger 1.2.1 不支持 TC26x/TC27x 等 TC2xx**。其它 TC33x/TC35x/TC36x/TC38x/TC39x 需对应的 iLLD/逐飞库、启动/链接脚本和编译参数（扩展的 `device` 支持它们，但需匹配的调试工程），详见 3.14。
- **DAS 安装包**：Infineon 闭源免费软件，仓库不直接分发；按 2.4 从官方页面下载（需 myInfineon 账号）。
- **`zf_device_config.a`**：TASKING 二进制库未链接；相关设备（如摄像头）若用到需自行用 GCC 重新生成/替换。
- **UCB/BMHD 写入**（TC377）有锁片风险，操作前务必确认并在 `launch.json` 加 `ucbWrite: true`；详见 3.6.5。TC264 的 BMHD 位于 PFlash 0x80000000/0x80020000，随 HEX 一起烧写，用 ADS 等工具时注意包含。
- **许可**：
  - 逐飞 TC377 / TC264 开源库：GPL3.0（分别见 `projects/MyTc377App/libraries/doc/`、`projects/MyTc264App/libraries/doc/` 的 `GPL3_permission_statement.txt` 与 `version.txt`）；
  - 英飞凌 iLLD：Boost Software License / Infineon 许可（源文件头保留原声明）；
  - AURIX Debugger 扩展：MIT（fabtrie/vscode-aurix-debugger）；
  - Infineon TAS/DAS：Infineon 官方许可，按官方安装包安装；
  - TriCore GCC 工具链：来自 RT-Thread/toolchains-ci v1.12（GCC 13.4.1）。
- **参考链接**：
  - AURIX Debugger（VS Code 扩展，`fabtrie.aurix-debugger`）：<https://marketplace.visualstudio.com/items?itemName=fabtrie.aurix-debugger>
  - 扩展源码/文档/板级 cfg：<https://github.com/fabtrie/vscode-aurix-debugger>
  - Infineon TAS/DAS 下载页：<https://softwaretools.infineon.com/tools/com.ifx.tb.tool.infineontoolaccesssockettas>（介绍页 <https://www.infineon.com/cms/en/product/promopages/das/>）
  - TriCore GCC 13.4.1 Windows 包：<https://github.com/RT-Thread/toolchains-ci/releases/tag/v1.12>
  - 逐飞 TC377 开源库：由用户提供并打包在此仓库的 `projects/MyTc377App/libraries/` 中（原始发布见逐飞科技）


## 3.14 其他 TC 芯片适配（TC264 等）

仓库现在带两个逐飞开源库工程，支持情况如下：

| 工程 | 芯片 | 编译（TriCore GCC） | VS Code 扩展烧录/调试 | 说明 |
|---|---|---|---|---|
| `projects/MyTc377App` | TC377 / TC37x | ✅ 已验证：`text=69832 data=1800 bss=2632`，`app.hex=201783` 字节 | ✅ 可配置（`device: "TC37x"`，硬件未实测） | 主工程，部署默认自检对象 |
| `projects/MyTc264App` | TC264 / TC26xB | ✅ 已验证：`text=57826 data=1808 bss=1824`，`app.hex=167856` 字节 | ❌ 不支持：AURIX Debugger 1.2.1 仅支持 TC33x/TC35x/TC36x/TC37x/TC38x/TC39x，无 TC26x | 只有 `.vscode/tasks.json`，没有 `launch.json`；烧录/调试需 ADS 或其它支持 TC26x 的调试器 |
| TC33x / TC35x / TC36x / TC38x / TC39x | 对应芯片 | 需自行移植对应逐飞库/iLLD、链接脚本与编译参数 | 扩展的 `device` 支持（需匹配的调试工程） | 本仓库未包含这些芯片的逐飞库工程 |
| TC27x / TC29x 等其它 TC2xx | — | 需自行移植 | ❌ 扩展不支持 | — |

### TC264 工程怎么用

- 打开 `projects\MyTc264App`，按 **Ctrl+Shift+B** 或运行 `python tools\build.py`，生成 `build/app.elf`、`app.hex`、`app.map`。
- 编译参数（见 `projects\MyTc264App\tools\build.py`）：`-mcpu=tc26xx`（选择工具链的 `tc161` multilib，TC1.6.1）+ `-D__CPU__=tc26xb -D__HIGHTEC__ -Wno-unknown-pragmas`。
- 链接脚本 `TC264_Library.ld` 按原 `Lcf_Tasking_Tricore_Tc.lsl` 改写：BMHD_0 在 0x80000000、复位入口 0x80000020、BMHD_1 在 0x80020000、trap 表 0x80000100/0x800F6000、CPU0/CPU1 共享中断向量表 0x800F4000、`.data/.bss` 放在 DSRAM1（默认宿主 CPU1）、CPU0 栈/CSA 在 DSRAM0 顶部。
- **TC264 不能用 VS Code F5 / GUI 烧录或调试**：扩展没有 `TC26x` 设备支持；GUI 可以切换工程后点“编译”，但“烧录/调试”按钮在该工程没有调试配置时会明确报错/提示。需要烧录调试请用 ADS 或等到扩展支持 TC26x 后再补 `launch.json`。
- 详细移植说明见 [projects/MyTc264App/README.md](projects/MyTc264App/README.md)。

### 想再适配别的 TC 芯片（逐飞库 + GCC 套路）

1. 找对应芯片的逐飞开源库（ADS 工程，含 `libraries/infineon_libraries`、`Lcf_Tasking_Tricore_Tc.lsl`）；
2. 用当前 ADS `.cproject` 生成 `tools/include.rsp`（头文件路径）与 `tools/illd_sources.txt`（排除项之外的 iLLD `.c`），先做逐文件 `tricore-elf-gcc -c` 编译普查；
3. 用 `#ifdef __TASKING__` 隔离 `#pragma section ...` 等 TASKING 专有语法；检查 `IFX_INTERRUPT` 里的 `vectabNum` 是否被字符串化为 C 三元表达式（若是，改成数字或适配宏）；
4. 按 LSL 写 GNU ld 链接脚本：把 BMHD/复位入口/trap 表/中断向量表基址按芯片实际地址固定放置（不要靠段名排序或单输出段内 `. =` 推 VMA），定义 `__USTACK/__ISTACK/__CSA/__INTTAB/__TRAPTAB/__A0_MEM` 等启动符号，生成 `__clear_table/__copy_table`；注意 TC2xx 与 TC3xx 的架构/启动差异；
5. 在 `tools/build.py` 设置匹配的 CPU 参数（TC377 用 `-mtc162`，TC264 用 `-mcpu=tc26xx`）与 `-D__CPU__=<型号>`，编译链接并检查 ELF/HEX 地址布局；
6. 调试/烧录前先确认 AURIX Debugger 的 `device` 支持列表；不支持就如实说明需要 ADS 或其它工具。
