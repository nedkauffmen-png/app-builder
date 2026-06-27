# Adulting

Short, judgment-free micro-lessons on the stuff school didn't teach you — taxes, leases, paychecks, doctor visits. Built as a TikTok-style vertical card experience on mobile web.

This repo is the **MVP**: Next.js (App Router) + TypeScript + Tailwind v4 + JSON-defined lessons, deployable to Vercel as a fully static site.

## Stack

- **Framework**: Next.js 15 (App Router, RSC)
- **Language**: TypeScript
- **Styling**: Tailwind CSS v4 (`@import "tailwindcss"`)
- **Content**: JSON lessons in `content/lessons/`, validated with Zod
- **Markdown rendering**: `react-markdown` + `remark-gfm` (used inside step bodies)
- **Icons**: `lucide-react`
- **Hosting**: Vercel (`next build` produces a fully static site)
- **SEO**: per-lesson metadata, JSON-LD `HowTo` structured data, sitemap, robots, dynamic OG image

## Quickstart

```bash
npm install
npm run dev
# → http://localhost:3000
```

Useful scripts:

```bash
npm run build              # production build
npm run start              # serve the built app
npm run typecheck          # TS only
npm run lint               # ESLint via next lint
npm run lessons:validate   # validate every JSON lesson against the schema
```

## Project layout

```
app/
  layout.tsx                 # site shell, header, footer, metadata
  page.tsx                   # home: categories + featured + grid
  sitemap.ts                 # auto-generated sitemap.xml
  robots.ts                  # robots.txt
  opengraph-image.tsx        # default OG card (1200×630)
  not-found.tsx
  lesson/[slug]/page.tsx     # lesson detail w/ StepScroller
  category/[slug]/page.tsx   # category index
components/
  LessonCard.tsx             # grid card (default | featured | compact)
  StepScroller.tsx           # vertical snap-scroll card UI ("the TikTok bit")
  CategoryPill.tsx
  ShareButton.tsx            # Web Share API w/ clipboard fallback
  Disclaimer.tsx
  Markdown.tsx
lib/
  lessons.ts                 # Zod schema + filesystem loader
  cn.ts
content/
  lessons/*.json             # one lesson per file (see schema below)
scripts/
  validate-lessons.ts        # runnable Zod validator (npm run lessons:validate)
```

## Adding a new lesson

1. Create `content/lessons/<slug>.json`.
2. Use the schema below. The `slug` field must match the filename and be kebab-case.
3. Run `npm run lessons:validate` to confirm it parses.
4. `npm run dev` will pick it up automatically. In production, it's compiled into the static build.

### Lesson schema (Zod, see [`lib/lessons.ts`](lib/lessons.ts))

```ts
type Lesson = {
  slug: string;                            // kebab-case, matches filename
  title: string;                           // "How do I read a lease?"
  category: "money" | "housing" | "health";
  durationMin: number;                     // 1–60, integer
  difficulty?: "beginner" | "intermediate" | "advanced";
  summary: string;                         // 1-sentence, plain English (10–280 chars)
  steps: { title: string; body: string }[]; // 1–15 steps; body is Markdown
  checklist?: string[];                    // shown as an interactive checklist card
  disclaimer?: string;                     // shown on the outro card
  relatedSlugs?: string[];                 // explicit related lessons; falls back to same-category
  tags?: string[];                         // SEO keywords
  updatedAt?: string;                      // ISO date for sitemap
};
```

Markdown is supported in `step.body` (GFM — lists, links, bold, code, blockquotes).

## UX pattern: vertical card scroller

Each lesson is rendered as a sequence of full-viewport snap-scrolling cards:

1. **Intro** — title, summary, duration
2. **Step 1 … Step N** — one idea per screen
3. **Checklist** (if defined) — interactive, in-browser
4. **Outro** — disclaimer + share

This matches the TikTok attention pattern: one idea per swipe, fast, no LMS chrome.

## SEO

- Per-lesson `<title>`, `description`, canonical URL, OG, Twitter Card
- `HowTo` JSON-LD on every lesson page → eligible for rich results
- Auto-generated `sitemap.xml` and `robots.txt`
- Dynamic Open Graph image at the site root (`/opengraph-image`)

Set `NEXT_PUBLIC_SITE_URL` in your environment so canonical URLs and the sitemap point to the right domain.

## Deploying to Vercel

1. Push this repo to GitHub.
2. Import on [vercel.com/new](https://vercel.com/new).
3. Add an env var: `NEXT_PUBLIC_SITE_URL=https://your-domain.com`.
4. Deploy. Every PR gets a preview URL — drop those into TikTok / DMs.

## What's intentionally not here yet

These are the obvious next steps when this MVP gets traction:

- **Accounts & saves** — add [Supabase](https://supabase.com) (`auth` + a `bookmarks` table with RLS).
- **Progress tracking** — store per-step completion in Supabase or `localStorage` first.
- **Search** — current grid is fine for ~30 lessons; swap to client-side fuzzy search or [Algolia](https://www.algolia.com) when the catalog grows.
- **CMS** — move lessons from JSON in the repo to [Sanity](https://www.sanity.io) when non-engineers need to publish without a deploy.
- **Analytics** — drop in [PostHog](https://posthog.com) to see which lessons get opened, completed, and shared.
- **Native** — wrap the existing Next app as a PWA, then rebuild hot screens in Expo if retention justifies it.

## License

MIT (or whatever you prefer — update this section before publishing).
