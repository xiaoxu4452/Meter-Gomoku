# Meter Gomoku — 官网 / 文档站

桌面版授权码请联系 QQ 2166131315，交流群 1078273227、669067795。首次启动后请私聊发送机器码，激活后可离线使用。

Meter Gomoku（五子棋 AI 训练器）的静态官网与使用说明，包含主界面、计算分析、引擎设置等界面，
以及从开局到暂停键的完整操作指南。英文说明见 [README.en.md](README.en.md)。

当前桌面版 **4.58**：分析路线里的坐标悬浮即在棋盘上预览整条预估线路（半透明编号棋子，移开即消失）；
网页版禁手改为 Wenzhe Lu《ForbiddenPointFinder》参考实现的直译（修掉三三误判），网页计算器版本号 v20261214a。

> Rapfi 引擎源码与桌面发行版在**主仓库** <https://github.com/xiaoxu4452/Meter-Gomoku-AI-trainer-Line-Version>；
> 本仓库只放官网 / 文档站与网页版计算器。仓库分工、链接与版本对应见 [main-repo/README.md](main-repo/README.md)。

```
index.html            主站（单文件，中英切换、浅色/深色主题）
ui-4.52.html          4.52 桌面界面展示 + 复盘分析详细说明（布局 / 控制 / 图表 / 历史批量 / 报告 / 快捷键 / FAQ）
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

页面加载时会自己解析下载地址，全程不需要改页面：

1. **三个数据源，依次尝试** —— `api.github.com`（`releases?per_page=10`）→ 同一个接口走
   `gh-proxy.com`（CORS 可读，限流额度与本机 IP 分开）→ `ungh.cc`（免 key 的 GitHub 数据镜像，
   但它的列表有缓存，发布后可能还停留在上一版）；
2. **按发布时间找最新 tag** —— 自己按 `published_at` 排序（不用 GitHub 的 `/latest`，它按
   `created_at`）；草稿永远跳过，**预发布（prerelease）只在没有正式版时才算**；
3. **版本号取 tag** —— tag 不是数字时才退回发行标题里的版本号（老版本有过 tag 4.50 / 标题 4.51）；
4. **取这一版实际发布的主文件** —— 该 release 里按优先级挑：安装包 `.exe` → 其它 `.exe` →
   压缩包（`.7z/.zip/.rar/.tar.gz/…`）→ 其它可下载文件；`.sig/.sha256/.txt` 这类绝不会被当成主文件。

所以**文件名、扩展名随便变**：`MeterGomoku-Setup-4.53.exe`、`meter-gomoku-4.523.7z` 都能跟到，
按钮上也会显示对应的 `v4.52.7` / `38.9 MB`（体积按实际文件算）。页面停留超过 10 分钟、
切回标签页、或每 15 分钟自动重查。

**已知版本不会被降级**：镜像的列表可能比实际落后，所以如果一个来源给出的版本比已知的旧，
标签保持不动（缓存里记了 `published_at`，旧的直接被丢掉）。

**兜底共四层**：

| 层 | 来源 | 失效场景 |
|---|---|---|
| 1 | `api.github.com` | 被墙 / 限流（403） |
| 2 | `gh-proxy.com` + 同一接口 | 镜像自身也被限流（共用额度） |
| 3 | `ungh.cc` | 数据滞后，或也不通 |
| 4 | `localStorage` 缓存（7 天，**先应用再请求**） | 首次访问 / 换设备 / 超 7 天 |
| 5 | HTML 里的无版本静态地址 | 仅当资产不叫固定名 |

第五层的 `https://github.com/xiaoxu4452/Meter-Gomoku/releases/latest/download/MeterGomoku-Setup.exe`
永远指向**真正的**最新一版：所以即使前三层全部失效、标签还停在上一版，点下去下载到的仍是最新安装包。
它只需要资产叫 `MeterGomoku-Setup.exe`；若该名不存在，页面在解析到真实文件时会直接把链接改指过去 ——
只有"三层都不通 + 无缓存 + 资产非固定名"同时发生才会落到 404，这种情况下页面上的
「直接打开 release 页面」链接永远有效。

发布用 `tools/publish-release.ps1`（固定名上传 + 发布后自检）：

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
calc/guide.html   完整使用说明（中英对照，含棋谱库、标注快捷键与官方平衡点说明）
calc/app.js       棋盘绘制、分析调度、设置与中英切换
calc/worker.js    引擎桥接 + 资源预加载进度
calc/sw.js        COOP/COEP 注入、外壳与引擎缓存、镜像回退
calc/engine/      Rapfi WASM 与 NNUE 权重（约 41 MB）
calc/serve.py     本地预览（带 COOP/COEP 头）
calc/manifest.json、theme.js、icon-*.png
                  可安装为独立应用（PWA 外壳、主题色与图标）
```



