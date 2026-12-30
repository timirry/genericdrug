# genericdrug.world

Static, English-first multilingual information site for the World Generic Drug Alliance, a Hong Kong-registered not-for-profit public-interest organisation initiated by medical experts, pharmaceutical manufacturers, API and intermediate enterprises, research institutions and universities.

It publishes INN-keyed generic medicine profiles and sourced innovative-medicine news worldwide. The site provides information, not professional medical advice; for all questions about generic medicines, please contact us. Manufacturer and supplier names are deliberately omitted.

## What is in the repository

| Path | Purpose |
| --- | --- |
| `data/drugs.json` | 72 medicine profiles. Edit names, category, form, strengths, English intro, use and review date here. The `source` field is internal only and is not published. |
| `data/news.json` | 112 sourced innovative-medicine news items. Edit title, slug, date, category, summary, sourceName and sourceUrl here. |
| `i18n/<lang>.json` | UI strings and translated policy pages for en, es, fr, zh, de, pt, it, ja, ar, ru. |
| `i18n/content-<lang>.json` | Translated news titles/summaries and medicine intro/use for each non-English language. English uses the source data files. |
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

Expected summary: `72 profiles, 112 news items x 10 languages, 13 categories, 2338 sitemap URLs`. Never edit files inside `dist/` directly; the script recreates it from scratch.

## Languages

Ten languages: English (en), Spanish (es), French (fr), Simplified Chinese (zh), German (de), Portuguese (pt), Italian (it), Japanese (ja), Arabic (ar) and Russian (ru).

- English is the primary language and lives at the domain root; others live under `/<code>/` (for example `/de/`, `/zh/`).
- Every page carries canonical and reciprocal `hreflang` tags for all ten languages, plus `x-default` pointing to English.
- Arabic pages set `dir="rtl"` on `<html>` and use RTL CSS overrides; other languages are left-to-right.
- News titles/summaries and medicine intro/use are translated per language in `i18n/content-<lang>.json`; a visible notice still marks non-English body text as a translation of the English source for medical-accuracy transparency.
- To adjust interface wording, edit `ui` keys in `i18n/<lang>.json`. Any missing key falls back to English.

## Medicine profile URLs

Each medicine has a canonical profile URL on the main domain, for example:

- `https://genericdrug.world/drugs/sotorasib/`
- `https://genericdrug.world/zh/drugs/sotorasib/`

Cloudflare Pages serves the same `dist/` files on every custom hostname, so a per-drug hostname root such as `https://sotorasib.genericdrug.world/` resolves to the site homepage, not that medicine's profile. All internal links, canonical URLs, `hreflang` alternates, JSON-LD URLs and sitemap entries therefore use the main-domain `/drugs/<slug>/` paths, which are verified to serve the correct profile. Individual per-drug DNS hostnames remain configured but are not used as canonical URLs.

## Newsroom

- `/news/` lists all 112 sourced items with search and category filters; each item has a detail page at `/news/<slug>/`, in all ten languages.
- Items whose title or summary mentions a medicine in `data/drugs.json` show a **drug tag** under the article that links directly to that medicine's canonical profile, for example `https://genericdrug.world/drugs/orforglipron/`. 19 English items currently have such exact matches; all ten language versions are generated (190 tag links).
- Every news article also links to up to three medicine profiles in the mapped therapeutic area, plus four related news items, so crawler-discoverable internal links flow to the canonical `/drugs/<slug>/` profiles.
- Medicine pages with matching news show a "Related news" card linking back to the articles.
- Article dates are the original public-source dates. Do not rewrite them to artificially refresh stories.

## Updating content

Content lives in `data/news.json`, `data/drugs.json` and `i18n/*.json`. Edit those files and rebuild with the command above; the generated `dist/` is what Cloudflare Pages serves.

## Local content admin (demo only)

A browser-based local admin is included for editing news and medicine profiles. Start it with:

```powershell
powershell -ExecutionPolicy Bypass -File .\admin\server.ps1
```

Open `http://localhost:8770/` and sign in with the demo credentials `admin` / `wgda-demo-2026`. The page lists all 112 news items and 72 medicine profiles, supports add/edit/delete, writes changes back to the JSON files, and has a **Rebuild site** button. Credentials can be overridden with `WGDA_ADMIN_USER` and `WGDA_ADMIN_PASS`.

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

Current deployment:

- GitHub repository: `https://github.com/timirry/genericdrug`, production branch `main`.
- Cloudflare Pages project: `generic-drug`, connected to the GitHub repository. Pushing to `main` triggers a production deployment.
- Build settings: **Build command empty**, **Build output `dist`**, **Root directory `/`**.

Custom domains added:

- `genericdrug.world`
- `www.genericdrug.world`
- One hostname per medicine: `<drug-slug>.genericdrug.world`

Cloudflare Pages does **not** accept `*.genericdrug.world` as a Pages custom-domain entry, so each drug hostname is registered individually. DNS contains proxied CNAME records from each hostname to `generic-drug.pages.dev`. These per-drug hostnames are legacy entries: all canonical medicine URLs use `https://genericdrug.world/drugs/<slug>/` on the main domain, so no hostname-specific routing is required and no `_routes.json` is generated.

Workers AI:

- A **Workers AI** binding named `AI` is configured in Cloudflare Dashboard → **Workers & Pages** → **generic-drug** → **Settings → Bindings**. `wrangler.toml` also declares `[ai] binding = "AI"` for local parity.
- `functions/api/ask.js` responds to `POST /api/ask` and uses the current `@cf/meta/llama-3.3-70b-instruct-fp8-fast` model. If a model is deprecated or the binding is missing, the API returns a safe fallback message directing visitors to the contact page.
- The local demo admin in `admin/` is not deployed; only `dist/` is published.

Do **not** use GitHub Pages. GitHub's Pages limits state it is not intended for online business or commercial-transaction sites, and free-account Pages requires a public repository.

## SEO notes

- 2338 sitemap URLs cover all ten languages, all medicine profiles, condition/topic clusters, FAQ pages and all news pages on the main domain. Submit `https://genericdrug.world/sitemap.xml` in Google Search Console.
- Every canonical page has a self-referencing canonical URL and ten reciprocal `hreflang` alternates plus `x-default`. English canonical pages use localized titles and descriptions; some non-English static/policy pages still reuse English titles (see `i18n/content-<lang>.json` for translated news and drug text).
- Medicine pages use `MedicalWebPage` + `MedicalEntity` JSON-LD (not `Drug`, which triggers Google's empty rich-result warning when offers/reviews are absent); category/index pages use `CollectionPage`; news detail pages use `NewsArticle` + `BreadcrumbList` with `about` pointing at matched `MedicalEntity` profiles; the home page uses `Organization` + `WebSite`.
- Google's current Article guidance says structured-data properties are recommended, not required. The generated markup still includes headline, description, ISO 8601 `datePublished`/`dateModified` with timezone, organization author, publisher, article section, breadcrumbs and an absolute `image` URL on every news detail page. Matched-drug articles use the drug packaging illustration; other articles use `news-default.svg` (1200x675). News pages also emit `og:type="article"` and `article:published_time`/`article:modified_time`; other pages keep `og:type="website"` and the LOGO as `og:image`.
- Visible publication dates match the structured dates. Do not change item dates to make old stories look new; Google warns against artificial refreshing.
- Google removed breadcrumb trails from mobile results in January 2025; markup is still valid for desktop. FAQ rich results ended for all sites in May 2026 for Google, but `FAQPage` JSON-LD is still emitted for GEO/answer-engine parsing and sits alongside `MedicalWebPage`.
- No Google news sitemap is generated: Google limits it to URLs published in the last two days and 1,000 entries. These 112 items are historical and remain in the regular sitemap with their original dates.
- Title and meta description have no official Google length limit; the generator keeps decisive words early and only appends the brand to news titles of 45 characters or fewer, so longer headlines are not pushed past practical display width. Simplified Chinese uses `hreflang="zh-Hans"`, which Google's docs explicitly list as a supported ISO 15924 script code.
- Medicine and news content is server-rendered; client-side JavaScript only filters cards. Medicine profiles are keyed to INN only; manufacturer and supplier names are deliberately absent.
- **Ranking is not guaranteed.** Google states there is no way to automatically rank first; keyword-in-domain has little effect, `changefreq`/`priority` are ignored, and health content is held to higher accuracy expectations. Clear canonical URLs and internal links improve crawlability, not a guaranteed position.

## Google SEO integration

Google integration is active and live:

- **Search Console verification** uses a DNS TXT record on the Cloudflare zone, not an HTML meta tag. The record `genericdrug.world TXT "google-site-verification=k5Eh-OgJxEpVWVtWG7FkeK-P39QFV6RmPn-XVfXwq5U"` is in place. Keep this record; removing it breaks verification.
- **Google Tag Manager** container `GTM-P7XP3VFS` is injected into the `<head>` of every generated page via `$gtmId` in `scripts/build.ps1`. The snippet loads `https://www.googletagmanager.com/gtm.js?id=GTM-P7XP3VFS` and initializes `dataLayer`. Configure tags, GA4 and any other tracking inside the GTM container itself — no site rebuild is needed for changes made in GTM.

To change the container, update `$gtmId` in `scripts/build.ps1`, rebuild, and commit `scripts/build.ps1` plus the regenerated `dist/` to `main`.

In [Google Search Console](https://search.google.com/search-console), the `genericdrug.world` property is verified via the DNS record; open **Sitemaps** and submit `sitemap.xml` to finish indexing setup.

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
