import "server-only";
import { promises as fs } from "node:fs";
import path from "node:path";
import { type Lesson, type CategorySlug, LessonSchema } from "./lessons-shared";

export {
  CATEGORIES,
  LessonSchema,
  LessonStepSchema,
  getCategory,
} from "./lessons-shared";
export type { Lesson, LessonStep, CategorySlug } from "./lessons-shared";

const LESSONS_DIR = path.join(process.cwd(), "content", "lessons");

let _cache: Lesson[] | null = null;

async function readLessonFiles(): Promise<Lesson[]> {
  const entries = await fs.readdir(LESSONS_DIR);
  const jsonFiles = entries.filter((f) => f.endsWith(".json"));

  const lessons: Lesson[] = [];
  for (const file of jsonFiles) {
    const fullPath = path.join(LESSONS_DIR, file);
    const raw = await fs.readFile(fullPath, "utf8");
    let parsed: unknown;
    try {
      parsed = JSON.parse(raw);
    } catch (err) {
      throw new Error(`Invalid JSON in ${file}: ${(err as Error).message}`);
    }
    const result = LessonSchema.safeParse(parsed);
    if (!result.success) {
      throw new Error(
        `Invalid lesson "${file}":\n${result.error.issues
          .map((i) => `  - ${i.path.join(".")}: ${i.message}`)
          .join("\n")}`,
      );
    }
    lessons.push(result.data);
  }

  return lessons.sort((a, b) => a.title.localeCompare(b.title));
}

export async function getAllLessons(): Promise<Lesson[]> {
  if (process.env.NODE_ENV === "production" && _cache) return _cache;
  const lessons = await readLessonFiles();
  if (process.env.NODE_ENV === "production") _cache = lessons;
  return lessons;
}

export async function getLessonBySlug(slug: string): Promise<Lesson | null> {
  const lessons = await getAllLessons();
  return lessons.find((l) => l.slug === slug) ?? null;
}

export async function getLessonsByCategory(category: CategorySlug): Promise<Lesson[]> {
  const lessons = await getAllLessons();
  return lessons.filter((l) => l.category === category);
}

export async function getRelatedLessons(lesson: Lesson, limit = 3): Promise<Lesson[]> {
  const all = await getAllLessons();
  const bySlug = new Map(all.map((l) => [l.slug, l]));

  const explicit = lesson.relatedSlugs
    .map((s) => bySlug.get(s))
    .filter((l): l is Lesson => Boolean(l) && l!.slug !== lesson.slug);

  if (explicit.length >= limit) return explicit.slice(0, limit);

  const sameCategory = all.filter(
    (l) =>
      l.category === lesson.category && l.slug !== lesson.slug && !explicit.includes(l),
  );

  return [...explicit, ...sameCategory].slice(0, limit);
}
