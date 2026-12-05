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

页面加载时会按这个顺序解析下载地址，全程不需要改页面：

1. **按时间找最新 tag** —— 读 `api.github.com` 的 releases 列表，**按 `published_at` 排序**（不用
   GitHub 的 `/latest`，它按 `created_at`），取第一个有安装包的已发布版本；
2. **版本号取 tag** —— tag 不是数字时才退回发行标题里的版本号（老版本有过 tag 4.50 / 标题 4.51 的情况）；
3. **取这一版实际发布的文件** —— 该 release 里 `.exe` 且名字含 `setup` 的资产，它的真实
   `browser_download_url` 直接写进按钮。

所以**文件名随便叫**：`MeterGomoku-Setup-4.53.exe`、`Meter.Gomoku_Setup.4.516.exe` 都能被认出来，
按钮上也会显示对应的 `v4.523` / `38.9 MB`。页面停留超过 10 分钟或切回标签页时会重查一次。

HTML 里的初始 `href` 是**不带版本号**的静态地址，作为 API 打不开时的兜底：

```
https://github.com/xiaoxu4452/Meter-Gomoku/releases/latest/download/MeterGomoku-Setup.exe
```

这条地址永远不会因为发新版而失效（GitHub 自己解析 latest）。它唯一的条件是资产叫
`MeterGomoku-Setup.exe`；如果你只传了带版本的名字，走 API 的访客照样能下到，只有 API 也不通的
访客会落到这条固定地址 —— 所以推荐**两个名字各传一份**，或者干脆用固定名。

解析结果会存进 `localStorage`（7 天过期），下次打开先按缓存绑好链接，再去请求 API：
即使这次 API 被墙，回访者仍能直接点下载，而不是落到兜底页。

发布用 `tools/publish-release.ps1`（按固定名上传 + 发布后自检）：

```powershell
# 发布
.\tools\publish-release.ps1 -Installer "C:\...\MeterGomoku-Setup-4.53.exe" -Tag 4.53
# 核对线上现在会发什么（稳定链接的 HTTP 码 + 最新 tag / 体积）
.\tools\publish-release.ps1 -Check
```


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


