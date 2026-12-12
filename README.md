# genericdrug.world

Static, English-first multilingual information site for the World Generic Drug Alliance (世界仿制药联盟), a Hong Kong-registered not-for-profit public-interest organisation initiated by medical experts, pharmaceutical manufacturers, API and intermediate enterprises, research institutions and universities.

It publishes INN-keyed generic medicine profiles and sourced innovative-medicine news worldwide. The site provides information, not professional medical advice; for all questions about generic medicines, please contact us. Manufacturer and supplier names are deliberately omitted.

## What is in the repository

| Path | Purpose |
| --- | --- |
| `data/drugs.json` | 60 medicine profiles. Edit names, category, form, strengths, English intro, use and review date here. The `source` field is internal only and is not published. |
| `data/news.json` | 100 sourced innovative-medicine news items. Edit title, slug, date, category, summary, sourceName and sourceUrl here. |
| `i18n/en.json`, `zh.json`, `es.json`, `fr.json` | UI strings for English, Simplified Chinese, Spanish and French, plus translated policy page bodies for non-English languages. |
| `content/*.html` | English page templates: home, medicine index/detail, news index/detail, policies and sources. Non-English policy pages come from the `pages` object in each `i18n` file. |
| `assets/template.html` | Shared head, header, footer, language switcher, LOGO and SEO tags. |
| `assets/styles.css` | Styling, responsive layout, language switcher, news cards and chat widget. |
| `assets/app.js` | Client-side search and filters on the medicine index and news index. |
| `assets/chat.js` | Front-end for the AI information assistant. |
| `assets/logo.png`, `assets/wg-alliance-logo.png` | Site-ready 256px LOGO and its full-resolution source. |
| `assets/packshots/` | Drop `assets/packshots/<slug>.png` here to replace an SVG placeholder with an authorised packshot. |
| `scripts/build.ps1` | Zero-dependency generator. Reads the files above and writes `dist/`. |
| `admin/server.ps1`, `admin/index.html` | Local demo admin for editing news and medicine profiles. |
| `functions/api/ask.js` | Cloudflare Pages Function for the AI assistant. Kept at repo root; Pages discovers it automatically. |
| `wrangler.toml` | Pages output directory and Workers AI binding. |
| `dist/` | Generated static site. This is what Cloudflare Pages serves. |

## Local rebuild

On Windows PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1
```

Expected summary: `60 profiles, 100 news items x 4 languages, 13 categories, 732 sitemap URLs`. Never edit files inside `dist/` directly; the script recreates it from scratch.

## Languages

- English is the primary language and lives at the domain root.
- Other languages live under `/zh/`, `/es/` and `/fr/`.
- Every page carries canonical and `hreflang` tags for all four languages, plus `x-default`.
- Medicine descriptions currently use the English source text on all language versions; non-English medicine pages show a visible notice that the translation is being prepared. Add translated fields per drug in a future pass if required.
- To adjust wording, edit `ui` keys in `i18n/*.json`. Any missing key falls back to English.

## Per-drug hostnames

Each medicine has its own hostname, for example:

- `https://sotorasib.genericdrug.world/`
- `https://sotorasib.genericdrug.world/zh/`

The old paths such as `/drugs/sotorasib/` are 301-redirected to the English drug hostname via the generated `dist/_redirects` file.

## Newsroom

- `/news/` lists all 100 sourced items with search and category filters; each item has a detail page at `/news/<slug>/`, in all four languages.
- Items whose title or summary mentions a medicine in `data/drugs.json` show a **drug tag** under the article that links directly to that medicine's hostname, for example `https://orforglipron.genericdrug.world/`. Seven items currently have such exact matches; all four language versions are generated (28 tag links).
- Every news article also links to up to three medicine profiles in the mapped therapeutic area, plus four related news items, so crawler-discoverable internal links flow to the per-drug hostnames.
- Medicine pages with matching news show a "Related news" card linking back to the articles.
- Article dates are the original public-source dates. Do not rewrite them to artificially refresh stories.

## Updating content

Content lives in `data/news.json`, `data/drugs.json` and `i18n/*.json`. Edit those files and rebuild with the command above; the generated `dist/` is what Cloudflare Pages serves.

## Local content admin (demo only)

A browser-based local admin is included for editing news and medicine profiles. Start it with:

```powershell
powershell -ExecutionPolicy Bypass -File .\admin\server.ps1
```

Open `http://localhost:8770/` and sign in with the demo credentials `admin` / `wgda-demo-2026`. The page lists all 100 news items and 60 medicine profiles, supports add/edit/delete, writes changes back to the JSON files, and has a **Rebuild site** button. Credentials can be overridden with `WGDA_ADMIN_USER` and `WGDA_ADMIN_PASS`.

This is a **local demo only**: no HTTPS, fixed demo credentials, no audit log or role management. Do not expose it publicly. For production, use Git-backed Decap CMS with GitHub login, or a Cloudflare Workers + D1 admin with HTTPS and real authentication.

## Configurable contact details

At the top of `scripts/build.ps1`:

```powershell
$email = 'timirry@foxmail.com'
$whatsappHandle = 'timirry'
$whatsappNumber = ''
```

- `$email` is used on contact pages and in per-ingredient `mailto:` links.
- `$whatsappHandle` is the displayed name.
- `$whatsappNumber` must be the full international number, digits only (example: `85253923643`). It is currently empty because `timirry` is a handle, not a dialable number. With it empty, WhatsApp opens with a general pre-filled message but no specific recipient. Fill it before launch and rebuild for a direct chat link.

## Packaging images

57 drugs now use real outer-packaging photographs downloaded from the manufacturer's official sites and stored as `assets/packshots/<slug>.png`. The remaining drugs fall back to a neutral SVG at `dist/packshots/<slug>.svg`. To add or replace a real packshot, place an authorised image at:

```text
assets/packshots/<slug>.png
```

Then rebuild. If the PNG exists, it is used instead of the SVG. Use the drug slug from `data/drugs.json` as the filename.

## Deploy to GitHub + Cloudflare Pages

1. Push the repository:

```bash
git init
git add .
git commit -m "Initial genericdrug.world site"
git branch -M main
git remote add origin https://github.com/<your-account>/<your-repo>.git
git push -u origin main
```

2. Cloudflare Dashboard → **Workers & Pages** → **Create** → **Pages** → **Connect to Git**. Select the repository.

3. Build settings:
   - **Build command:** leave empty / `None` (generated `dist/` is committed).
   - **Build output directory:** `dist`
   - **Root directory:** `/`

4. Custom domains:
   - Add `genericdrug.world`.
   - Add `*.genericdrug.world` as a wildcard custom domain so per-drug hostnames work.
   - Optionally add `www.genericdrug.world` with a redirect to the apex.

5. DNS at registrar: use Cloudflare nameservers. Keep apex and wildcard records proxied (orange cloud).

6. Workers AI:
   - The binding is declared in `wrangler.toml` as `AI`.
   - Also check Dashboard → Workers & Pages → your Pages project → **Settings → Bindings** that an AI binding named `AI` exists. If not, add it there.
   - The function is `functions/api/ask.js` and responds to `POST /api/ask`.
   - In local preview the assistant shows a fallback message; it only answers once deployed with the AI binding.

7. SSL/TLS: **Full**, Always Use HTTPS on, Brotli on.

Do **not** use GitHub Pages. GitHub's Pages limits state it is not intended for online business or commercial-transaction sites, and free-account Pages requires a public repository.

## SEO notes

- 732 sitemap URLs cover all four languages, all per-drug hostnames and all news pages. Submit `https://genericdrug.world/sitemap.xml` in Google Search Console. Each per-drug hostname serves the same `robots.txt`/sitemap through the wildcard domain; verify each property in Search Console.
- Every page has a unique title, description, self-referencing canonical URL and four reciprocal `hreflang` alternates plus `x-default`.
- Medicine pages use `MedicalWebPage` + `Drug` JSON-LD; category/index pages use `CollectionPage`; news detail pages use `NewsArticle` + `BreadcrumbList` with `about` pointing at matched `Drug` entities on their own hostnames; the home page uses `Organization` + `WebSite`.
- Google's current Article guidance says structured-data properties are recommended, not required. The generated markup still includes headline, description, ISO 8601 `datePublished`/`dateModified` with timezone, organization author, publisher, article section, breadcrumbs and an absolute `image` URL on every news detail page. Matched-drug articles use the drug packaging illustration; other articles use `news-default.svg` (1200x675). News pages also emit `og:type="article"` and `article:published_time`/`article:modified_time`; other pages keep `og:type="website"` and the LOGO as `og:image`.
- Visible publication dates match the structured dates. Do not change item dates to make old stories look new; Google warns against artificial refreshing.
- Google removed breadcrumb trails from mobile results in January 2025; markup is still valid for desktop. FAQ rich results ended for all sites in May 2026, so no FAQ markup is used.
- No Google news sitemap is generated: Google limits it to URLs published in the last two days and 1,000 entries. These 100 items are historical and remain in the regular sitemap with their original dates.
- Title and meta description have no official Google length limit; the generator keeps decisive words early and only appends the brand to news titles of 45 characters or fewer, so longer headlines are not pushed past practical display width. Simplified Chinese uses `hreflang="zh-Hans"`, which Google's docs explicitly list as a supported ISO 15924 script code.
- Medicine and news content is server-rendered; client-side JavaScript only filters cards. Medicine profiles are keyed to INN only; manufacturer and supplier names are deliberately absent.
- **Ranking is not guaranteed.** Google states there is no way to automatically rank first; keyword-in-domain has little effect, `changefreq`/`priority` are ignored, and health content is held to higher accuracy expectations. The hostname strategy and internal links improve clarity and crawlability, not a guaranteed position.

## Before you go live — unresolved items

1. **Remaining packshots.** `apalutamide`, `baloxavir-marboxil` and `tenofovir-disoproxil` still use SVG placeholders because no matching official product page was found. Add authorised images following the naming rule above. Keep the image-usage authorisation on file.
2. **AI guardrail testing.** Test the assistant in at least four languages and confirm it never returns prices, offers, dosage advice, manufacturer names or approval claims. Tighten the system prompt in `functions/api/ask.js` if needed.
3. **Medical reviewer.** Google treats health content as YMYL. A named reviewer with verifiable credentials and review dates is still needed; placeholder names or attributing regulator content to invented experts are deliberately not used because that would be misleading.
4. **Contact domain.** `timirry@foxmail.com` is a personal mailbox. Use `info@genericdrug.world` with SPF, DKIM and DMARC records, then update `$email` and rebuild.
5. **WhatsApp policy.** Meta prohibits promoting or trading medicines on WhatsApp. Keep it to general questions; never send catalogues, prices, offers or marketing templates.
6. **Regulatory review.** Profiles summarise public information, not regulatory approvals. Have counsel review target markets, especially oncology, immunomodulatory agents and metabolic products.
7. **Entity details.** Business Registration No. 77821548 and the Mong Kok registered address are now published in the footer, about/terms pages and Organization JSON-LD. Confirm that the English name matches the registered legal name exactly.
8. **Territorial scope.** Consider an IP-based notice or geo-scope statement for US/EU consumer traffic.
9. **Backup.** Keep an offline repo copy and an independent registrar/DNS fallback: Cloudflare can suspend accounts first and discuss later.
10. **News source diversity.** Several `data/news.json` items link to the same FDA annual approval index. Replace those with individual primary-source pages where available; more distinct, attributable sources are better for a health topic.
11. **Article-specific images.** The generated `news-default.svg` is a neutral fallback. Google prefers an image that represents the specific story; add a licensed 16:9 image per news item where possible.

Content on this site is informational and is not medical, legal or regulatory advice.
