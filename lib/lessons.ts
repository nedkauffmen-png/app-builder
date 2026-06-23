import "server-only";
import fs from "fs";
import path from "path";
import type { Lesson, Category } from "./types";
export { ALL_CATEGORIES, CATEGORY_META } from "./constants";

const LESSONS_DIR = path.join(process.cwd(), "content/lessons");

function readLessonFile(filename: string): Lesson | null {
  try {
    const raw = fs.readFileSync(path.join(LESSONS_DIR, filename), "utf-8");
    return JSON.parse(raw) as Lesson;
  } catch {
    return null;
  }
}

export function getAllLessons(): Lesson[] {
  const files = fs.readdirSync(LESSONS_DIR).filter((f) => f.endsWith(".json"));
  return files
    .map((f) => readLessonFile(f))
    .filter((l): l is Lesson => l !== null)
    .sort((a, b) => a.title.localeCompare(b.title));
}

export function getLessonBySlug(slug: string): Lesson | null {
  return readLessonFile(`${slug}.json`);
}

export function getLessonsByCategory(category: Category): Lesson[] {
  return getAllLessons().filter((l) => l.category === category);
}

export function searchLessons(query: string): Lesson[] {
  const q = query.toLowerCase().trim();
  if (!q) return getAllLessons();
  return getAllLessons().filter(
    (l) =>
      l.title.toLowerCase().includes(q) ||
      l.summary.toLowerCase().includes(q) ||
      l.category.toLowerCase().includes(q) ||
      l.steps.some(
        (s) =>
          s.title.toLowerCase().includes(q) || s.body.toLowerCase().includes(q)
      )
  );
}

export function getRelatedLessons(lesson: Lesson): Lesson[] {
  return lesson.relatedSlugs
    .map((slug) => getLessonBySlug(slug))
    .filter((l): l is Lesson => l !== null);
}
