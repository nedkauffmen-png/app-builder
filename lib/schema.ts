import { z } from "zod";

export const CATEGORY_KEYS = [
  "money",
  "housing",
  "health",
  "work",
  "legal",
  "life",
] as const;

export type CategoryKey = (typeof CATEGORY_KEYS)[number];

export const CATEGORIES: Record<
  CategoryKey,
  { label: string; emoji: string; blurb: string }
> = {
  money: {
    label: "Money",
    emoji: "💸",
    blurb: "Taxes, banking, budgets, and the boring stuff that pays off.",
  },
  housing: {
    label: "Housing",
    emoji: "🏠",
    blurb: "Leases, deposits, roommates, and not getting scammed.",
  },
  health: {
    label: "Health",
    emoji: "🩺",
    blurb: "Insurance, doctors, prescriptions — without the panic.",
  },
  work: {
    label: "Work",
    emoji: "💼",
    blurb: "Offers, salary talks, two weeks notice, and benefits.",
  },
  legal: {
    label: "Legal",
    emoji: "📜",
    blurb: "Contracts, disputes, and knowing when to ask a pro.",
  },
  life: {
    label: "Life",
    emoji: "🌱",
    blurb: "Cooking, laundry, errands, and small wins that compound.",
  },
};

export const StepSchema = z.object({
  title: z.string().min(1),
  body: z.string().min(1),
});

export const LessonFrontmatterSchema = z.object({
  slug: z
    .string()
    .min(1)
    .regex(/^[a-z0-9-]+$/, "slug must be lowercase-kebab-case"),
  title: z.string().min(1).max(120),
  category: z.enum(CATEGORY_KEYS),
  durationMin: z.number().int().positive().max(60),
  difficulty: z
    .enum(["beginner", "intermediate", "advanced"])
    .default("beginner"),
  summary: z.string().min(10).max(280),
  steps: z.array(StepSchema).min(1).max(15),
  checklist: z.array(z.string().min(1)).optional(),
  scripts: z
    .array(
      z.object({
        when: z.string().min(1),
        say: z.string().min(1),
      }),
    )
    .optional(),
  disclaimer: z.string().optional(),
  relatedSlugs: z.array(z.string()).default([]),
  tags: z.array(z.string()).default([]),
  publishedAt: z
    .union([
      z.string().regex(/^\d{4}-\d{2}-\d{2}/, "publishedAt must start with YYYY-MM-DD"),
      z.date(),
    ])
    .transform((v) => (v instanceof Date ? v.toISOString().slice(0, 10) : v.slice(0, 10)))
    .optional(),
});

export type LessonFrontmatter = z.infer<typeof LessonFrontmatterSchema>;
export type Step = z.infer<typeof StepSchema>;

export type Lesson = LessonFrontmatter & {
  /** Absolute URL path for this lesson. */
  href: string;
};
