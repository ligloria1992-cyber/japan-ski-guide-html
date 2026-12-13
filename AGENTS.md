# AGENTS.md — 雪程日本 / Yukimichi Japan（純靜態雙語網站）

- **專案路徑**：`C:\Users\TI\.gemini\antigravity\scratch\japan-ski-guide-html\`
- **GitHub**：`https://github.com/ligloria1992-cyber/japan-ski-guide-html`（`main` 分支）
- **正式網址（Vercel）**：`https://japan-ski-guide-html.vercel.app/`
- **架構**：純靜態多頁 HTML + CSS + vanilla JS（零 React／零 Next.js），由 `scripts/build-site.ps1` 一鍵生成 392 頁（177 個實景日本雪場 × 繁中／英文＋核心頁），並以 `scripts/verify-site.ps1` 驗證。

## 必須遵守的專案規則
1. **零猜測官方資料**：雪道名、門票、交通、住宿、Live Cam 只採官方來源（存於 `data/official-course-names.json`、`data/enriched-links.json` 等）；官網未列雪道名一律寫「官方未有列出雪道名」。
2. **禁止內部字詞**：全站不可出現「已核實」「待確認」「478 雪場」「開放日」或任何寫作備註與缺字斷句（`、、`）。
3. **合法素材**：官方雪道圖 PDF 只外連不下載；照片只用已授權 Wikimedia Commons 並於詳情頁及 `/sources/` 保留署名。
4. **每次更新標準流程**：
   - 修改 `scripts/build-site.ps1`（必須以 **UTF-8 BOM** 儲存）→ 執行建置（自動同步 `llms.txt`、`llms-full.txt`、JSON-LD、`sitemap.xml`、`robots.txt`）→ 執行 `scripts/verify-site.ps1` 全數通過 → `git commit` & `git push origin main`（Vercel 自動部署）。
5. **追蹤與驗證**：全站 `<head>` 緊接後方維持單一 Google 代碼 `GTM-MW2BQGHM`（連 `G-DSRLNBKLKN`），根目錄保留 `google19a52ab076f9e967.html`（已自 `sitemap.xml` 排除）。
