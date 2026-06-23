import { promises as fs } from "node:fs";
import path from "node:path";
import { z } from "zod";

export const CATEGORIES = [
  { slug: "money", title: "Money", emoji: "💸", blurb: "Taxes, paychecks, debt, savings." },
  { slug: "housing", title: "Housing", emoji: "🏠", blurb: "Leases, deposits, roommates, rent." },
  { slug: "health", title: "Health", emoji: "🩺", blurb: "Insurance, appointments, prescriptions." },
] as const;

export type CategorySlug = (typeof CATEGORIES)[number]["slug"];

export const LessonStepSchema = z.object({
  title: z.string().min(1).max(80),
  body: z.string().min(1),
});

export const LessonSchema = z.object({
  slug: z
    .string()
    .min(1)
    .regex(/^[a-z0-9-]+$/, "slug must be kebab-case (a-z, 0-9, -)"),
  title: z.string().min(3).max(120),
  category: z.enum(["money", "housing", "health"]),
  durationMin: z.number().int().min(1).max(60),
  difficulty: z.enum(["beginner", "intermediate", "advanced"]).default("beginner"),
  summary: z.string().min(10).max(280),
  steps: z.array(LessonStepSchema).min(1).max(15),
  checklist: z.array(z.string().min(2).max(160)).optional(),
  disclaimer: z.string().max(400).optional(),
  relatedSlugs: z.array(z.string()).default([]),
  updatedAt: z.string().optional(),
  tags: z.array(z.string()).optional(),
});

export type Lesson = z.infer<typeof LessonSchema>;
export type LessonStep = z.infer<typeof LessonStepSchema>;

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
    (l) => l.category === lesson.category && l.slug !== lesson.slug && !explicit.includes(l),
  );

  return [...explicit, ...sameCategory].slice(0, limit);
}

export function getCategory(slug: string) {
  return CATEGORIES.find((c) => c.slug === slug);
}
