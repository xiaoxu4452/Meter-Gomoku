# Meter Gomoku — 官网 / 文档站

Meter Gomoku（五子棋 AI 训练器）的静态官网与使用说明，包含主界面、计算分析、引擎设置等界面，
以及从开局到暂停键的完整操作指南。英文说明见 [README.en.md](README.en.md)。

```
index.html            主站（单文件，中英切换、浅色/深色主题）
ui-4.52.html          4.52 桌面界面展示（复盘分析 / 控制栏 / 图表滑块 / 设置）
preview/app-*.html    界面冻结页：主界面 / 复盘分析 / 设置，中英 × 浅深共四份
preview/calc-4.52.css 冻结页共用的 4.52 样式（旧页仍用 preview/calc.css）
preview/app.css       软件本体样式（旧版）
preview/assets/*.png  界面用的棋盘与静态位图
assets/calc.png       站点图标 / favicon
assets/calc-og.png    1200×630 社交分享缩略图
```

冻结页是把界面代码在没有宿主的浏览器里渲染一遍后导出的静态 HTML：脚本已全部移除、棋盘等 canvas
已烤成内联位图，所以只读、不会跑逻辑；语言与主题各一份文件，主站切换时直接互换 iframe 的 `src`。


- 下载最新桌面版本：<https://github.com/xiaoxu4452/Meter-Gomoku/releases>


## 发布新版本：下载链接不用改

页面上所有下载按钮都指向**不带版本号**的地址：

```
https://github.com/xiaoxu4452/Meter-Gomoku/releases/latest/download/MeterGomoku-Setup.exe
```

`releases/latest/download/<asset>` 由 GitHub 自己解析到最新一版，所以发布新版本**不需要改页面**，
也不依赖任何脚本或 API —— 即使访问不了 `api.github.com`，按钮照样下载最新包。

代价只有一条约定：**安装包资产必须叫 `MeterGomoku-Setup.exe`**（版本号放在 tag 和发行标题里）。
文件名或地址里带版本号（`…-4.523.exe`、`releases/download/4.523/…`）都会在下一版发布时失效。

用 `tools/publish-release.ps1` 发布即可自动遵守这条约定（它会把文件按固定名上传）：

```powershell
# 发布
.\tools\publish-release.ps1 -Installer "C:\...\MeterGomoku-Setup-4.53.exe" -Tag 4.53
# 发布前/后核对线上会发什么
.\tools\publish-release.ps1 -Check
```

页面里还留了一条自愈路径：`api.github.com` 能连通时，JS 会读最新 release 的版本号与体积来标注按钮
（`v4.523`、`38.9 MB`）；万一把资产传成了别的名字，它也会临时把链接改指到那个真实文件。
但这只是兜底，别依赖它。


## 两个在线计算器

| 入口 | 是什么 | 地址 |
|---|---|---|
| `/calc/` | **Meter Web**，本站自研的网页版计算器：桌面版同款仪表盘与胜率条、平衡点、双色 AI、15 种棋盘配色、棋子样式与思考时间可调 | <https://xiaoxu4452.github.io/Meter-Gomoku/calc/> |
| 外链 | **Rapfi 官方计算器**（gomocalc，Rapfi 作者维护） | <https://www.gomocalc.com/#/> |

`/calc/` 是纯静态的 HTML + CSS + JS：`worker.js` 用 `importScripts` 加载 Rapfi 的
WebAssembly 构建并直接跑引擎协议，`sw.js` 注入 COOP/COEP（让 pthread 多线程可用）并把
41 MB 的引擎与权重缓存进 Cache Storage；站点无法访问时会按顺序改走 GitHub 公共镜像。
它只做计算，不含对弈、复盘、识图、连线。

```
calc/index.html   界面（竖屏棋盘在上、仪表盘在下；横屏两栏）
calc/guide.html   完整使用说明（中英对照，左侧目录随章节自动生成）
calc/app.js       棋盘绘制、分析调度、设置与中英切换
calc/worker.js    引擎桥接 + 资源预加载进度
calc/sw.js        COOP/COEP 注入、外壳与引擎缓存、镜像回退
calc/engine/      Rapfi WASM 与 NNUE 权重（约 41 MB）
calc/serve.py     本地预览（带 COOP/COEP 头）
calc/manifest.json、theme.js、icon-*.png
                  可安装为独立应用（PWA 外壳、主题色与图标）
```


