# Yukimichi Japan（雪程日本）

Bilingual (Traditional Chinese & English) static guide to Japanese ski resorts, snow conditions, lift passes, and skill-level planning.

- **Live site:** https://japan-ski-guide-html.vercel.app/

## Key Sections

- [`/resorts/`](https://japan-ski-guide-html.vercel.app/resorts/) — Complete Japanese ski resort directory with regional filters, resort detail pages, and course/elevation data.
- [`/snow/`](https://japan-ski-guide-html.vercel.app/snow/) — Snow condition overview and regional snowpack reports.
- [`/passes/`](https://japan-ski-guide-html.vercel.app/passes/) — Multi-resort lift pass comparison (Epic Pass, Ikon Pass, Hakuba Valley, Niseko United, etc.).
- [`/levels/beginner/`](https://japan-ski-guide-html.vercel.app/levels/beginner/) — Beginner-friendly ski resorts and gentle terrain recommendations.
- [`/levels/intermediate/`](https://japan-ski-guide-html.vercel.app/levels/intermediate/) — Intermediate resorts, cruising runs, and progression terrain.

## Static Build & Verification

Run the static site generator and verification checks from the repository root on Windows PowerShell:

```powershell
# Rebuild generated static HTML, sitemap, and AI/SEO files
powershell -ExecutionPolicy Bypass -File scripts/build-site.ps1

# Verify links, metadata, structured data, and required assets
powershell -ExecutionPolicy Bypass -File scripts/verify-site.ps1

# Optional local preview server
powershell -ExecutionPolicy Bypass -File scripts/serve.ps1
```
