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

export function getCategory(slug: string) {
  return CATEGORIES.find((c) => c.slug === slug);
}
