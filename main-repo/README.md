# 主仓库 / Main repository

桌面端（C++ / Win32 + WebView2 宿主、界面打包、Rapfi 引擎源码与原生二进制）的**唯一主仓库**是：

**<https://github.com/xiaoxu4452/Meter-Gomoku-AI-trainer-Line-Version>**

本仓库（`Meter-Gomoku`）只是官网 / 文档站 + 网页版计算器，不包含桌面端的 C++ 源码。

## 两个仓库的分工

| 内容 | 主仓库 `Meter-Gomoku-AI-trainer-Line-Version` | 本仓库 `Meter-Gomoku` |
| --- | --- | --- |
| 桌面端宿主源码（`host/`，C++ Win32 + WebView2） | ✅ | — |
| 界面源码与打包产物（`ui/`，`calc.js` / `bridge.js`） | ✅ | — |
| Rapfi 引擎源码（`rapfi/`）与原生二进制（`rapfi-native/`） | ✅ | — |
| 识图 / 连线（`vision/`） | ✅ | — |
| 实验记录与手册（`draft/`、`docs/`） | ✅ | — |
| 桌面安装包与便携版 Release | ✅ **发布在这里** | 镜像一份安装包 |
| 官网 / 文档站（`index.html`、`ui-*.html`、`preview/`） | — | ✅ |
| 网页版计算器（`calc/`，WebAssembly 引擎） | — | ✅ |

## 常用链接

- 源码：<https://github.com/xiaoxu4452/Meter-Gomoku-AI-trainer-Line-Version>
- 桌面版 Release（安装包 + 便携版）：<https://github.com/xiaoxu4452/Meter-Gomoku-AI-trainer-Line-Version/releases>
- 问题反馈 / 建议：<https://github.com/xiaoxu4452/Meter-Gomoku-AI-trainer-Line-Version/issues>
- 本仓库的桌面版镜像：<https://github.com/xiaoxu4452/Meter-Gomoku/releases>
- 网页版计算器：<https://xiaoxu4452.github.io/Meter-Gomoku/calc/>
- 官网：<https://xiaoxu4452.github.io/Meter-Gomoku/>

## 版本对应

两个仓库按同一版本号发布，例如 **4.58**：

- 主仓库：<https://github.com/xiaoxu4452/Meter-Gomoku-AI-trainer-Line-Version/releases/tag/4.58>（`MeterGomoku-Setup-4.58.exe`、`Meter.Gomoku.4.580-portable.7z`）
- 本仓库：<https://github.com/xiaoxu4452/Meter-Gomoku/releases/tag/4.58>（`MeterGomoku-Setup.exe`，恒定下载地址）

## 构建与发布（维护者）

- 桌面端构建：开发工作区 `Meter-Gomoku-new\Source\tools\build-trainer.ps1`，产出 `Desktop GomokuTrainer.exe`、`Review and analyze.exe` 与 `calc\ui.pak`。
- 安装包：`Source\installer\MeterGomoku.iss`（Inno Setup 7）。
- 网页版：`calc/` 为静态资源，引擎是 Emscripten 编译的 Rapfi（single / multi simd128）。

## English

The desktop application (C++ Win32 + WebView2 host, packaged UI, Rapfi engine source and native
binaries) lives in the main repository:
<https://github.com/xiaoxu4452/Meter-Gomoku-AI-trainer-Line-Version>. This repository only hosts the
website / documentation and the web calculator; releases are published from the main repository and
mirrored here under the same version number.
