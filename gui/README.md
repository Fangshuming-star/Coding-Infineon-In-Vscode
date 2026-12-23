# Infineon GUI 使用说明

`gui/infineon_gui.py` 是 Infineon AURIX TC3xx 的图形化辅助工具，用 Python 标准库 tkinter 编写，提供**编译、清理、烧录、复位、暂停/继续/单步、关闭调试会话、串口监视器**等功能。仓库自带两个工程：`MyTc377App`（TC377/TC37x，编译 + 扩展烧录调试）与 `MyTc264App`（TC264/TC26xB，**仅编译**；AURIX Debugger 不支持 TC26x）。烧录和调试通过 VS Code 扩展 AURIX Debugger 自带的 `aurix-hub` 调试服务完成，界面本身不包含任何个人路径，所有路径都会自动识别。

## 1. 启动方式

- 双击 `gui\run_gui.bat`（使用 PATH 中的 `python` 启动）；
- 或在仓库/任意目录执行：

```powershell
python gui\infineon_gui.py
```

- 可选依赖：串口监视器需要 `pyserial`：

```powershell
pip install pyserial
# 或
pip install -r gui\requirements-gui.txt
```

不装 `pyserial` 只影响串口监视器，编译/烧录/调试不受影响。

## 2. 界面区域

1. **顶部标题与副标题**：标题固定一行，副标题单独一行，窗口可自由拉伸。
2. **工程**：显示当前工程文件夹；支持手动输入（按回车或点“应用”）、“浏览...”选择、“自动检测”、“打开 VS Code”。启动时若用户配置里的工程无效或不存在，会自动重新搜索工程，不会被旧机器配置卡住。
3. **环境与目标芯片**：
   - “调试芯片”下拉框：选择 `TC33x`…`TC39x`，选择后立即写入 `.vscode\launch.json` 的 `device`；
   - “刷新环境”按钮：重新检测编译器、DAS/TAS、调试服务、VS Code 扩展、调试探头、Python；
   - 环境状态分左右两列等宽显示，每项名称固定宽度、值自动换行，文字不会互相覆盖或被截断。
4. **操作**：两排按钮，覆盖编译、清理、烧录、运行控制、串口监视器。
5. **输出日志**：显示编译/烧录/调试服务输出以及错误信息（错误为红色）。
6. **底部状态栏**：显示任务进度、当前任务状态、调试会话状态（会话状态、launch 阶段、各内核状态与 PC）。

## 3. 每个按钮的作用

| 区域 | 按钮 | 作用 |
|---|---|---|
| 工程 | 浏览... | 选择工程文件夹，选择后自动应用 |
| 工程 | 自动检测 | 自动搜索有效工程并保存到用户配置 |
| 工程 | 应用 | 应用当前输入的工程路径（或在输入框按回车），重新读取 `launch.json` 并刷新环境 |
| 工程 | 打开 VS Code | 用 VS Code 打开当前工程文件夹 |
| 环境 | 刷新环境 | 重新执行环境自动识别 |
| 操作 | 编译 | 运行 `python tools\build.py` 增量编译（快捷键 Ctrl+Shift+B） |
| 操作 | 清理 | 清理目标文件后全量编译（`build.py clean`，保留 `build/tmp`） |
| 操作 | 编译+烧录 | 先编译，再烧录并复位运行 |
| 操作 | 烧录运行 | 通过 `aurix-hub` 打开会话、烧录 `launch.json` 的 `flashFiles`，复位后运行 |
| 操作 | 烧录暂停 | 烧录后停在复位入口，便于观察、单步或看寄存器 |
| 操作 | 串口监视器 | 打开串口监视器窗口（自动检测端口、响应式布局） |
| 操作 | 复位运行 | 对当前 GUI 会话复位后继续运行 |
| 操作 | 复位暂停 | 复位后停在复位向量 |
| 操作 | 暂停 | 暂停所有运行中的内核 |
| 操作 | 继续 | 继续运行所有已暂停的内核 |
| 操作 | 单步 | 对第一个处于暂停状态的内核执行一条指令 |
| 操作 | 关闭会话 | 关闭 GUI 打开的 `infineon-gui` 会话，释放探头给 VS Code 使用 |
| 串口监视器 | 自动识别端口 | 重新扫描串口并选中推荐端口 |
| 串口监视器 | 刷新 | 刷新串口列表，尽量保留当前选择 |
| 串口监视器 | 打开串口 / 关闭串口 | 打开或关闭选中的串口 |
| 串口监视器 | 清空 | 清空串口接收区 |
| 串口监视器 | 发送(换行) | 向串口发送输入内容并追加 `\r\n` |

## 4. 芯片选择与 `launch.json` 联动

- 下拉框选择芯片后，会调用 `on_device_change`：
  - 保存到用户配置（`%APPDATA%\InfineonForCode\gui_config.json`）；
  - 找到工程下 `.vscode\launch.json` 中 `type == "aurixdbg"` 的配置，把 `device` 改成所选值并写回文件；
  - 若目标芯片不是 `TC37x`，日志会提示还需要匹配的启动文件、链接脚本和库（示例工程的链接脚本/启动代码/逐飞库是按 TC377 制作的）。
- 启动或切换工程时会读取 `launch.json` 的 `device`，若不在支持列表则回退到 `TC37x`。
- 如果当前工程没有 `.vscode/launch.json`（例如 `MyTc264App`），芯片下拉框只保存界面选择、不会写文件，日志会提示该工程只能编译，烧录/调试按钮不可用。

## 5. 环境自动识别说明

### 5.1 工程目录

优先级如下：

1. 命令行 `--project` 指定的目录（若存在）；
2. 用户配置 `%APPDATA%\InfineonForCode\gui_config.json` 中记录的工程，且目录存在并包含 `tools/build.py` 或 `.vscode/launch.json`；
3. 自动搜索：
   - `<仓库>/projects/*`（含 `tools/build.py` 或 `.vscode/launch.json` 的子目录）；优先选有 `.vscode/launch.json` 的调试工程，其中 `MyTc377App` 排在第一位；`MyTc264App`（TC264，仅编译）排在后面；
   - `<仓库>` 本身；
   - `<仓库>` 的父目录及其 `projects/*`；
   - 当前工作目录及其 `projects/*`。
4. 找不到时回退到 `<仓库>/projects/MyTc377App`，并在日志提示路径无效。

> 工程切换说明：`MyTc377App` 有完整调试配置（`device: TC37x`）；`MyTc264App` 是 TC264(TC26xB) 的 **仅编译** 工程（AURIX Debugger 1.2.1 不支持 TC26x，故无 `launch.json`）。切到 MyTc264App 后“编译/清理”可用，“烧录/调试”会提示缺少调试配置。

自动检测到的有效工程会写回用户配置。删除或移动仓库后，旧配置不会阻塞新机器上的自动检测。

### 5.2 编译器（TriCore GCC）

依次尝试：

- 环境变量 `TRICORE_GCC_BIN`；
- 仓库目录、仓库父目录、当前目录以及 `deploy_state.json` 中 `target`/`project` 指向目录下的 `tricore-gcc-*\bin`、`tricore-gcc-13.4.1\bin`；
- `TAS_INSTALL_DIR` 及其父目录下的 `tricore-gcc-*\bin`；
- 当前进程 `PATH` 与注册表（HKCU/HKLM `Environment\Path`）中的目录。

找到后会显示编译器版本；编译时 GUI 会把该 `bin` 目录放到子进程 `PATH` 最前面。找不到时环境区会提示运行 `deploy/deploy.py` 安装工具链，或手动加入 PATH / 设置 `TRICORE_GCC_BIN`。

### 5.3 DAS/TAS

依次检查：

- 环境变量 `TAS_INSTALL_DIR`（本身或其下 `DAS`）；
- `deploy_state.json` 中记录的 `das_dir`（`deploy.py` 复用外部 DAS 时会写入）；
- `deploy_state.json` 所在目录/目标目录下的 `DAS`；
- `<仓库>/DAS`、`<仓库>/../DAS`、当前目录及其父目录的 `DAS`；
- `Program Files` / `Program Files (x86)` 下的 `DAS64`、`Infineon\DAS`；
- PATH（进程 PATH 与注册表 PATH）中的目录及其 `bin` 父目录。

判定标准是存在 `bin\tas_server.exe`（或目录下直接有 `tas_server.exe`）。找到后编译/烧录子进程会获得 `TAS_INSTALL_DIR` 和 `DAS\bin` 的 PATH。

### 5.4 `aurix-hub` / VS Code 扩展 / 探头

- `aurix-hub.exe`：优先 `PATH` 中的 `aurix-hub`，其次 `%LOCALAPPDATA%\aurix-dbg\current\aurix-hub.exe` 及其它版本子目录，再其次 VS Code 扩展 `fabtrie.aurix-debugger-*\bin\aurix-hub.exe`；
- VS Code 扩展：搜索 `%USERPROFILE%\.vscode\extensions\fabtrie.aurix-debugger-*` 与 `.vscode-insiders` 对应目录；
- 调试探头：通过 PowerShell 查询 `Get-PnpDevice`，匹配 DAS/Infineon/FTDI/miniWiggler/JDS/DAP 或 `VID_058B`。没有探头不影响编译，只影响烧录/连接。

## 6. 自动识别串口端口

打开串口监视器后：

- 使用 `pyserial` 的 `list_ports.comports()` 列出所有 COM 口及描述（显示为 `COMx — 描述`）；
- 自动排序推荐：描述/厂商/硬件 ID 含 `USB`、`Serial`、`FTDI`、`CP210`、`CH340/CH341/CH343`、`STM32`、`Silicon Labs`、`CDC`、`ACM`、`UART` 的端口优先；含 `Bluetooth`/`蓝牙` 的端口降到最后；
- 打开对话框时自动刷新：优先选中用户上次保存且在线的端口，否则自动选择排序最靠前的推荐端口；
- 每 **1.5 秒**轮询端口变化：
  - 当前选中的端口消失时取消选择、清除手动选择标记并提示“已断开”；
  - 你尚未手动选择时，出现新端口会自动选中并提示；一旦你手动选择了端口，新端口只更新列表并提示，不覆盖你的选择；
  - 端口列表变化时自动更新下拉框；自动轮询不会频繁写用户配置，打开串口/手动选择/点“自动识别端口”时才保存；
- 串口窗口使用可伸缩网格布局，控件分两行排列，打开时按内容计算合适尺寸，支持高 DPI/窗口拉伸；串口读取线程不直接操作 Tk 控件，而是通过队列交给主线程刷新，关闭窗口会安全停止并回收线程；
- “自动识别端口”按钮：立即重新扫描并强制选中推荐端口；
- 手动选择端口、打开串口成功后，端口号保存到用户配置的 `serial_port`，波特率保存到 `serial_baud`。

## 7. 与 VS Code 调试会话互斥

同一个探头同一时间只能被一个客户端控制：

- 用 VS Code 按 F5 调试前，请先在 GUI 点“关闭会话”，否则会报 `busy` 或无法获取控制权；
- 反过来，VS Code 正在调试时 GUI 也可能提示被占用，需要先在 VS Code 停止调试（Shift+F5）；
- GUI 打开的会话名为 `infineon-gui`，带 `owner_pid`，GUI 退出后服务会自动清理。

## 8. 命令行（CLI）参数

```powershell
python gui\infineon_gui.py [--project <工程目录>] [--device <芯片>] <动作>
```

| 参数 | 作用 |
|---|---|
| `--check` | 打印工程有效性、编译器、DAS/TAS、aurix-hub、扩展、探头、Python 和产物状态 |
| `--build` | 命令行编译（增量） |
| `--clean` | 配合 `--build`：清理后全量编译 |
| `--flash` | 通过 `aurix-hub` 烧录并运行（需要探头） |
| `--halt` | 配合 `--flash`：烧录后暂停在入口；单独使用：暂停所有运行中的内核 |
| `--reset run` 或 `--reset halt` | 对当前 GUI 会话复位并运行/暂停 |
| `--resume` | 继续运行已暂停的内核 |
| `--step` | 单步执行 |
| `--close-session` | 关闭 GUI 调试会话 |
| `--open-vscode` | 用 VS Code 打开工程 |
| `--project <路径>` | 指定工程目录，覆盖自动检测结果 |
| `--device <芯片>` | 指定调试芯片（如 `TC37x`），覆盖 `launch.json` |

示例：

```powershell
python gui\infineon_gui.py --check
python gui\infineon_gui.py --build --clean
python gui\infineon_gui.py --flash --halt
python gui\infineon_gui.py --reset run
python gui\infineon_gui.py --close-session
```

`--check` 的退出码：0 表示工程有效且找到编译器，否则为 1（没有探头只显示 `[WARN]`，不影响退出码）。

## 9. 编译临时目录 `build/tmp`

从 Windows 权限受限的机器上反馈过 GCC 报错：

```text
Cannot create temporary file in C:\Users\<用户名>\AppData\Local\Temp\: Permission denied
```

现在编译临时文件统一放到工程目录下的 `build/tmp`：

- `projects/*/tools/build.py`（`MyTc377App` 与 `MyTc264App`）启动时创建 `build/tmp`，并把子进程环境变量 `TMP`、`TEMP`、`TMPDIR` 全部指向这个绝对路径；
- GUI 的“编译/清理”在调用 `build.py` 前也会设置同样的环境变量（双保险）；
- `deploy/deploy.py` 的编译自检同样设置；
- `clean` 只清理 `build/obj`，会保留/重建 `build/tmp`；
- 因此即使系统 `TEMP` 指向不存在或无权限的目录，也能正常编译。

## 10. 常见问题

**Q1：编译失败，报 `Cannot create temporary file in ...\Temp\: Permission denied`？**
确认使用的是最新代码；`build.py`、GUI、`deploy.py` 都应把 `TMP/TEMP/TMPDIR` 指向 `<工程>\build\tmp`。也可以手动删除对应工程的 `build\tmp` 后重试，或检查工程目录是否可写。

**Q2：烧录/调试报 `TAS: no device connected`？**
说明没检测到 miniWiggler/DAP 探头，或目标板没有供电。检查探头 USB、驱动（设备管理器中的 `Infineon DAS JDS Debug`）、DAP 排线和板子供电。没有探头时编译不受影响，这是正常现象。

**Q3：环境区显示找不到 `tricore-elf-gcc`？**
先运行 `python deploy\deploy.py` 完成工具链安装（默认安装到仓库所在目录或其父目录的 `tricore-gcc-13.4.1`）。也可以把 `tricore-gcc-13.4.1\bin` 加入用户 PATH，或设置环境变量 `TRICORE_GCC_BIN` 指向该 `bin` 目录，然后点“刷新环境”。

**Q4：环境区显示找不到 DAS/TAS？**
运行 `deploy.py` 并安装 `TAS_V8_5_0_SETUP.exe` 到 `<TARGET>\DAS`，或设置 `TAS_INSTALL_DIR` 指向 DAS 目录（需要存在 `bin\tas_server.exe`）。

**Q5：找不到 `aurix-hub` 或 VS Code 扩展？**
在 VS Code 扩展市场安装 `AURIX Debugger`（`fabtrie.aurix-debugger`），并在 VS Code 中启用一次，让扩展生成 `%LOCALAPPDATA%\aurix-dbg` 和 `aurix-hub.exe`。

**Q6：串口监视器提示需要 `pyserial`？**
执行 `pip install pyserial`（或 `pip install -r gui\requirements-gui.txt`）后重新打开串口监视器。

**Q7：自动检测不到工程？**
确认工程目录包含 `tools/build.py` 或 `.vscode/launch.json`，并位于 `<仓库>/projects/` 下；也可以点“浏览...”手动选择。

**Q8：串口列表里没有我的 COM 口？**
检查 USB 转串口驱动是否安装、是否被其他串口助手占用；点“刷新”或“自动识别端口”。蓝牙端口会被排在最后。

**Q9：切换到 `MyTc264App` 后能编译，但点烧录/调试报错或没反应？**
这是正常的：AURIX Debugger 1.2.1 不支持 TC26x，`MyTc264App` 故意没有 `launch.json`，只支持编译；烧录/调试 TC264 需要 ADS 或其它支持 TC26x 的调试器。GUI 此时会提示缺少调试配置或“没有 flashFiles 配置”。

**Q10：`--check` 报 `[WARN] 未找到 .vscode/launch.json`？**
说明该工程只能编译（如 `MyTc264App`）；`MyTc377App` 应包含 `.vscode/launch.json`，若缺失请确认工程复制完整。
