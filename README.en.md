# Meter Gomoku — Website

Static site and usage guide for Meter Gomoku, a Gomoku AI trainer for Windows. It covers the main
window, analysis tools and engine settings, plus a full walkthrough from starting a game to the
three-state pause key. Chinese version: [README.md](README.md).

```
index.html            main page (single file, ZH/EN toggle, light/dark theme)
ui-4.52.html          4.52 desktop interface (review analysis / controls / chart slider / settings)
preview/app-*.html    frozen interface pages: main, review analysis and settings, ZH|EN x light|dark
preview/calc-4.52.css the 4.52 stylesheet those pages were frozen against (older pages keep app.css)
preview/app.css       the app's own stylesheet (older pages)
preview/assets/*.png  board and static bitmaps used by the interface
assets/calc.png       site icon / favicon
assets/calc-og.png    1200×630 social preview image
```

The frozen pages are the real interface code rendered once in a browser without a host, then exported
as static HTML: every script is gone and the canvases are baked into inline bitmaps, so they are
read-only and run nothing. There is one file per language and theme, and the site swaps the iframe
`src` when either changes.


- Download the desktop version: <https://github.com/xiaoxu4452/Meter-Gomoku/releases>

## Publishing a release: the download link never changes

Every download button points at a **version-free** address:

```
https://github.com/xiaoxu4452/Meter-Gomoku/releases/latest/download/MeterGomoku-Setup.exe
```

GitHub resolves `releases/latest/download/<asset>` to the newest release itself, so shipping a new
version needs **no page edit**, no script and no API — even where `api.github.com` is unreachable the
button still fetches the current build.

There is one condition: **the installer asset must be named `MeterGomoku-Setup.exe`** (put the version
in the tag and the release title). A version in the file name (`…-4.523.exe`) or in the path
(`releases/download/4.523/…`) breaks the link as soon as the next release appears.

`tools/publish-release.ps1` follows the convention for you (it uploads the file under the fixed name):

```powershell
# publish
.\tools\publish-release.ps1 -Installer "C:\...\MeterGomoku-Setup-4.53.exe" -Tag 4.53
# verify what the site will serve
.\tools\publish-release.ps1 -Check
```

The page also keeps one self-healing path: when `api.github.com` is reachable, JavaScript reads the
newest release to label the button (`v4.523`, `38.9 MB`) and, if the asset was uploaded under a
different name, points the link at that real file. Treat it as a safety net, not the mechanism.

## Two online calculators

| Entry | What it is | URL |
|---|---|---|
| `/calc/` | **Meter Web** — this project's own web calculator: the desktop dashboard and win-rate bar, balance points, per-colour AI, 15 board palettes, stone style and think time | <https://xiaoxu4452.github.io/Meter-Gomoku/calc/> |
| External | **Rapfi official calculator** (gomocalc, maintained by the Rapfi author) | <https://www.gomocalc.com/#/> |

`/calc/` is plain static HTML + CSS + JS: `worker.js` loads the Rapfi WebAssembly build with
`importScripts` and speaks the engine protocol directly; `sw.js` injects COOP/COEP (so the pthread
build can use several threads) and caches the 41 MB engine package in Cache Storage; when the site
itself is unreachable the files are pulled through public GitHub mirrors instead. It is calculation
only — no play, review, vision or Link.

```
calc/index.html   UI (board above the dashboard in portrait, two columns in landscape)
calc/guide.html   the full manual (bilingual, with a left-hand contents list built from the sections)
calc/app.js       board drawing, search scheduling, settings, ZH/EN switching
calc/worker.js    engine bridge + asset preloading progress
calc/sw.js        COOP/COEP injection, shell and engine caches, mirror fallback
calc/engine/      Rapfi WASM and NNUE weights (~41 MB)
calc/serve.py     local preview with COOP/COEP headers
calc/manifest.json, theme.js, icon-*.png
                  installable as a standalone app (PWA shell, theme colour, icons)
```


