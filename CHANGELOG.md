# 更新记录（Changelog）

## 1.0.2 — 2026-12-23

- 新增 `projects/MyTc264App`：逐飞 TC264（TC26xB）E01 例程 + iLLD 的 TriCore GCC 编译工程（`-mcpu=tc26xx`，`tc161` multilib），实测 `text=57826 data=1808 bss=1824`，`app.hex=167856` 字节；新增 `TC264_Library.ld`、`trapvec.S`、`tools/` 与移植说明。
- 明确支持边界：AURIX Debugger 1.2.1 不支持 TC26x，因此 TC264 工程只提供编译（无 `launch.json`），烧录/调试需 ADS 或其它工具。
- GUI 自动检测工程时优先选择带 `.vscode/launch.json` 的 `MyTc377App`，`MyTc264App` 排在后面；切到无调试配置的工程时给出提示；`--check` 无 `launch.json` 时显示 `[WARN]`。
- `deploy.py` 第 6 步同时编译 TC377 与 TC264 两个示例工程做自检，摘要分别报告；复制工程时一并复制 `docs/`、`CHANGELOG.md`。已在新 ASCII 临时目录完整重跑部署（复用 DAS，TC377 88.1s、TC264 53.6s，退出码 0）。
- 新增 `docs/FILES.md`（文件清单、自动识别规则、验证状态、上传前检查清单）与 `CHANGELOG.md`。
- README 补充多芯片适配章节（3.14）、部署提示词/验证步骤/目录树/限制说明；`gui/README.md` 同步多工程与 TC264 说明。

## 1.0.1 — 2026-12-22

- 修复 GUI 小窗口/高 DPI 下标题截断、环境标签重叠、日志区不可见的问题：环境状态改为两列等宽 + 动态换行，精简按钮与布局，窗口可缩放（1000×660 起）。
- 修复串口监视器：修正端口扫描调用、改为响应式网格布局、读取线程改为队列交主线程刷新并安全回收、发送真正写入 `\r\n`；新增端口自动排序与刷新，手动选择不被新端口覆盖。
- 修复 GCC 临时目录权限报错：`build.py`、GUI、`deploy.py` 统一把 `TMP/TEMP/TMPDIR` 指向工程内 `build/tmp`；坏 TEMP 下 clean 编译通过。
- 移除仓库中的个人路径/姓名，示例统一改为占位符；工程、工具链、DAS、`aurix-hub`、扩展、探头、串口全部自动识别；`deploy.py` 默认目标为仓库目录，支持 `TAS_INSTALL_DIR`/注册表复用 DAS 并写入 `deploy_state.json.das_dir`。
- 新增 `gui/README.md` 图形界面详细使用说明；`gui --check`/`--build` 支持非默认工程；主窗口 busy 时禁止切换工程/芯片；芯片切换在任务开始时捕获。
- `build.py` 找不到工具链时输出中文错误并退出，不再抛 traceback。

## 1.0.0 — 2026-12-22

- 将逐飞 TC377 开源库（ADS/TASKING 工程）移植到 TriCore GCC 13.4.1：新增 `TC377_Library.ld`、`trapvec.S`，隔离 TASKING pragma，调整中断向量表宏与编译参数（`-mtc162`），工程可编译生成 `app.elf`/`app.hex`。
- 新增 `gui/infineon_gui.py`（tkinter 图形界面）与 `gui/run_gui.bat`：编译/清理/烧录/复位/暂停/继续/单步/关闭会话/串口监视器；通过扩展自带的 `aurix-hub` REST 服务烧录和调试；支持 CLI 模式。
- 新增 `deploy/deploy.py` 一键部署脚本（ASCII 路径校验、DAS 安装/复用、TriCore GCC 下载解压、用户 PATH、VS Code 扩展安装、编译自检、状态文件）。
- 新增完整 `README.md`：给 AI 的部署提示词、AI 部署手册、用户使用手册、FAQ、GCC 适配说明与限制。
