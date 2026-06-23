import "server-only";
import fs from "node:fs";
import path from "node:path";
import matter from "gray-matter";
import {
  CATEGORIES,
  CATEGORY_KEYS,
  type CategoryKey,
  type Lesson,
  LessonFrontmatterSchema,
} from "./schema";

const CONTENT_DIR = path.join(process.cwd(), "content", "lessons");

/**
 * Load and validate every lesson on disk.
 * Cached for the process lifetime to keep build/dev fast.
 */
let _cache: Lesson[] | null = null;

export function getAllLessons(): Lesson[] {
  if (_cache) return _cache;

  if (!fs.existsSync(CONTENT_DIR)) {
    _cache = [];
    return _cache;
  }

  const files = fs
    .readdirSync(CONTENT_DIR)
    .filter((f) => f.endsWith(".md") || f.endsWith(".mdx"));

  const lessons: Lesson[] = files.map((file) => {
    const filePath = path.join(CONTENT_DIR, file);
    const raw = fs.readFileSync(filePath, "utf8");
    const { data } = matter(raw);

    const parsed = LessonFrontmatterSchema.safeParse(data);
    if (!parsed.success) {
      const issues = parsed.error.issues
        .map((i) => `  - ${i.path.join(".") || "(root)"}: ${i.message}`)
        .join("\n");
      throw new Error(
        `Invalid lesson frontmatter in ${file}:\n${issues}\n` +
          `See lib/schema.ts for the full Lesson schema.`,
      );
    }

    const slug = parsed.data.slug;
    if (path.basename(file, path.extname(file)) !== slug) {
      throw new Error(
        `Lesson file "${file}" must be named "${slug}.md" to match its slug.`,
      );
    }

    return {
      ...parsed.data,
      href: `/lesson/${slug}`,
    };
  });

  lessons.sort((a, b) => {
    const da = a.publishedAt ?? "";
    const db = b.publishedAt ?? "";
    if (da !== db) return db.localeCompare(da);
    return a.title.localeCompare(b.title);
  });

  _cache = lessons;
  return _cache;
}

export function getLessonBySlug(slug: string): Lesson | undefined {
  return getAllLessons().find((l) => l.slug === slug);
}

export function getLessonsByCategory(category: CategoryKey): Lesson[] {
  return getAllLessons().filter((l) => l.category === category);
}

export function getRelatedLessons(lesson: Lesson, limit = 3): Lesson[] {
  const all = getAllLessons();
  const explicit = lesson.relatedSlugs
    .map((s) => all.find((l) => l.slug === s))
    .filter((l): l is Lesson => Boolean(l));

  if (explicit.length >= limit) return explicit.slice(0, limit);

  const fallback = all
    .filter(
      (l) =>
        l.slug !== lesson.slug &&
        l.category === lesson.category &&
        !explicit.some((e) => e.slug === l.slug),
    )
    .slice(0, limit - explicit.length);

  return [...explicit, ...fallback];
}

export function searchLessons(query: string): Lesson[] {
  const q = query.trim().toLowerCase();
  if (!q) return [];
  return getAllLessons().filter((l) => {
    const haystack = [
      l.title,
      l.summary,
      l.category,
      ...(l.tags ?? []),
      ...l.steps.map((s) => s.title),
    ]
      .join(" ")
      .toLowerCase();
    return haystack.includes(q);
  });
}

export function getAllCategoriesWithCounts(): Array<{
  key: CategoryKey;
  label: string;
  emoji: string;
  blurb: string;
  count: number;
}> {
  const counts = new Map<CategoryKey, number>();
  for (const l of getAllLessons()) {
    counts.set(l.category, (counts.get(l.category) ?? 0) + 1);
  }
  return CATEGORY_KEYS.map((key) => ({
    key,
    ...CATEGORIES[key],
    count: counts.get(key) ?? 0,
  }));
}
