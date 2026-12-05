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

On load the page resolves the download target itself, so a new release needs no page edit:

1. **newest tag by time** — it reads the `api.github.com` release list and sorts by `published_at`
   (not GitHub's `/latest`, which follows `created_at`), taking the first published release that
   actually carries an installer;
2. **version from the tag** — the tag wins; only when it is not numeric does the version in the
   release title take over (older releases were tagged `4.50` while titled 4.51);
3. **the file that release published** — the `.exe` whose name contains `setup`, bound through its
   own `browser_download_url`.

So **the file name is free**: `MeterGomoku-Setup-4.53.exe` or `Meter.Gomoku_Setup.4.516.exe` are both
recognised, and the button shows the matching `v4.523` / `38.9 MB`. The lookup repeats after ten
minutes or when the tab is brought back to the front.

The initial `href` in the markup is a **version-free** address, kept as the API-unreachable fallback:

```
https://github.com/xiaoxu4452/Meter-Gomoku/releases/latest/download/MeterGomoku-Setup.exe
```

It cannot go stale when a release is published (GitHub resolves `latest` itself). Its only condition is
that the asset is named `MeterGomoku-Setup.exe`; with a versioned name only, visitors whose API works
still get the file, while a visitor whose API is blocked falls back to this address — hence keeping
both names, or just the constant one.

The resolved answer is cached in `localStorage` for seven days and applied before the request is made,
so a returning visitor still gets a direct file link when the API has since become unreachable.

`tools/publish-release.ps1` publishes under the constant name and verifies the result:

```powershell
# publish
.\tools\publish-release.ps1 -Installer "C:\...\MeterGomoku-Setup-4.53.exe" -Tag 4.53
# check what the site serves right now (stable URL status + newest tag / size)
.\tools\publish-release.ps1 -Check
```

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


