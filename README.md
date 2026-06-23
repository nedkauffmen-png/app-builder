# Adulting 101

Short, embarrassment-free micro-lessons on the stuff no one taught you — taxes, leases, health insurance, salary negotiation, and more.

Built for a TikTok-style audience: mobile-first, fast to load, every lesson has a shareable URL.

## Stack

| Layer | Choice |
|---|---|
| Framework | Next.js 16 (App Router) + TypeScript |
| Styling | Tailwind CSS v4 |
| Content | JSON lessons in `content/lessons/` |
| Icons | Lucide React |
| Hosting | Vercel (recommended) |

## Getting started

```bash
npm install
npm run dev
```

Open [http://localhost:3000](http://localhost:3000).

## Adding lessons

Create a new JSON file in `content/lessons/` following the schema in `lib/types.ts`:

```ts
type Lesson = {
  slug: string          // kebab-case URL slug
  title: string         // "How do I read a lease?"
  category: Category    // "Money" | "Housing" | "Health" | "Work" | "Life Admin"
  durationMin: number   // estimated read time in minutes
  difficulty: "beginner" | "intermediate" | "advanced"
  emoji: string         // one emoji for the card visual
  summary: string       // one plain-English sentence
  steps: {
    title: string
    body: string
    script?: string     // optional copy-paste script for awkward conversations
  }[]
  checklist?: string[]  // interactive checklist at the end
  disclaimer?: string   // for legal/tax/medical topics
  relatedSlugs: string[]
}
```

No rebuild required — the loader reads files at build time via `generateStaticParams`. Just add a JSON file and deploy.

For CMS-managed content at scale, swap `lib/lessons.ts` for a Sanity or Contentful client.

## Project structure

```
app/
  page.tsx                 # Home feed
  lesson/[slug]/page.tsx   # Individual lesson
  category/page.tsx        # Category index
  category/[slug]/page.tsx # Category filtered view
  search/page.tsx          # Search page (SSR wrapper)
  search/SearchClient.tsx  # Client-side search + filter UI
  opengraph-image.tsx      # Auto-generated OG image
  manifest.ts              # PWA manifest
  sitemap.ts               # Auto-generated sitemap

components/
  Navbar.tsx               # Top bar + mobile bottom nav
  LessonCard.tsx           # Card used in feeds
  StepScroller.tsx         # Accordion step-by-step reader
  Checklist.tsx            # Interactive tap-to-check checklist
  CategoryBadge.tsx        # Colored category pill
  ShareButton.tsx          # Web Share API + clipboard fallback

content/lessons/           # JSON lesson files (add more here)
lib/
  types.ts                 # TypeScript types
  lessons.ts               # Server-only lesson loader (uses fs)
  constants.ts             # Client-safe category metadata
  utils.ts                 # cn(), absoluteUrl(), readingTimeLabel()
```

## UX patterns

- **One idea per screen** — accordion steps keep each concept focused
- **Copy-paste scripts** — for steps with an awkward conversation, a `script` field shows what to actually say
- **Interactive checklists** — tap items as you complete them
- **Share button** — uses Web Share API on mobile (sheet), clipboard fallback on desktop
- **Embarrassment-safe tone** — no jargon, no condescension in every lesson
- **Strong disclaimers** — taxes, legal, and medical lessons include explicit "not professional advice" banners

## Roadmap

- **Supabase** — saved lessons, reading progress, bookmarks
- **Sanity CMS** — non-engineer lesson publishing workflow
- **PostHog** — which lessons get opened, completed, and shared
- **Premium tracks** — "Tax season pack," "First apartment" bundle
- **Expo mobile** — native app once retention justifies it

## Deployment

Push to GitHub and connect to Vercel. Set `NEXT_PUBLIC_SITE_URL` to your domain for correct OG image URLs and sitemaps.

```env
NEXT_PUBLIC_SITE_URL=https://adulting101.app
```
