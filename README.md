# Adulting

3-minute lessons for the things school skipped — taxes, leases, jobs, health,
and other adulting basics. Built mobile-first for TikTok-driven traffic.

## Stack

- **Next.js 15** (App Router) + **TypeScript**
- **Tailwind CSS** for styling
- **Markdown + YAML frontmatter** for lesson content (`content/lessons/*.md`)
- **Zod** to validate lesson schema at build time
- **react-markdown + remark-gfm** for rendering step bodies
- Designed to deploy on **Vercel**

## Getting started

```bash
npm install
npm run dev
```

Open http://localhost:3000.

## Useful scripts

| Command | What it does |
| --- | --- |
| `npm run dev` | Local dev server with hot reload |
| `npm run build` | Production build (validates all lessons) |
| `npm start` | Run the production build |
| `npm run typecheck` | TypeScript check, no emit |
| `npm run lint` | ESLint |
| `npm run validate-content` | Validate every lesson against the schema |

## Adding a lesson

1. Create a new markdown file in `content/lessons/`. The filename must match
   the lesson slug — e.g. `negotiate-rent-without-being-weird.md`.
2. Fill in the YAML frontmatter. See [`lib/schema.ts`](./lib/schema.ts) for the
   full schema (the build will fail with a helpful error if anything is off).

Minimum frontmatter:

```yaml
---
slug: my-lesson
title: How do I do the thing?
category: money       # money | housing | health | work | legal | life
durationMin: 3
difficulty: beginner
summary: One plain-English sentence so people know what they're getting.
publishedAt: 2026-06-23
steps:
  - title: First, do this
    body: |
      Markdown supported here. **Bold**, [links](https://example.com), lists.
checklist:
  - One thing to bring
  - Another thing to bring
disclaimer: Educational only — not legal/tax/medical advice.
relatedSlugs:
  - some-other-lesson-slug
---
```

Run `npm run validate-content` to confirm it parses before you push.

## Project structure

```
app/
  page.tsx                 # Home (featured + grid)
  lesson/[slug]/page.tsx   # Lesson detail (TikTok-style step scroller)
  category/[slug]/page.tsx # Lessons by category
  categories/page.tsx      # All categories
  search/page.tsx          # Search
  about/page.tsx
  sitemap.ts               # SEO
  robots.ts
components/
  LessonCard.tsx
  StepScroller.tsx         # Vertical snap-scroll on mobile
  Checklist.tsx            # With localStorage persistence
  ScriptCard.tsx           # Copy-paste talking scripts
  ShareButton.tsx          # Web Share API + clipboard fallback
content/lessons/*.md       # All lesson content
lib/
  schema.ts                # Zod schema + category metadata
  lessons.ts               # Server-only loader
scripts/validate-content.ts
```

## What's intentionally not here yet

The MVP is content-only and static. The natural next steps, in roughly the
order you'd want them:

1. **Supabase** — accounts, bookmarks, lesson progress, magic-link auth
2. **Sanity / Contentful** — when non-engineers start publishing lessons
3. **PostHog** — track which lessons get opened, completed, and shared
4. **PWA shell** — installable, offline access for the checklist
5. **Expo wrapper** — if retention justifies a native shell

Each can slot in without rewriting the content layer — lessons stay the same
shape whether they come from the repo or a headless CMS.

## License

MIT
