import { notFound } from "next/navigation";
import Link from "next/link";
import type { Metadata } from "next";
import { ChevronLeft } from "lucide-react";
import {
  ALL_CATEGORIES,
  CATEGORY_META,
  getLessonsByCategory,
} from "@/lib/lessons";
import type { Category } from "@/lib/types";
import { LessonCard } from "@/components/LessonCard";

type Props = {
  params: Promise<{ slug: string }>;
};

function slugToCategory(slug: string): Category | null {
  return (
    ALL_CATEGORIES.find(
      (c) => c.toLowerCase().replace(" ", "-") === slug
    ) ?? null
  );
}

export async function generateStaticParams() {
  return ALL_CATEGORIES.map((c) => ({
    slug: c.toLowerCase().replace(" ", "-"),
  }));
}

export const dynamicParams = false;

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { slug } = await params;
  const category = slugToCategory(slug);
  if (!category) return {};
  const meta = CATEGORY_META[category];
  return {
    title: `${category} lessons`,
    description: meta.description,
  };
}

export default async function CategoryPage({ params }: Props) {
  const { slug } = await params;
  const category = slugToCategory(slug);
  if (!category) notFound();

  const lessons = getLessonsByCategory(category);
  const meta = CATEGORY_META[category];

  return (
    <div className="max-w-2xl mx-auto px-4 py-6 space-y-5">
      {/* Back */}
      <Link
        href="/category"
        className="inline-flex items-center gap-1 text-sm text-neutral-500 hover:text-neutral-800 transition-colors"
      >
        <ChevronLeft className="w-4 h-4" />
        All categories
      </Link>

      {/* Header */}
      <header
        className={`rounded-2xl border ${meta.border} ${meta.bg} p-5 space-y-1`}
      >
        <span className="text-4xl">{meta.emoji}</span>
        <h1 className={`text-2xl font-extrabold ${meta.color}`}>{category}</h1>
        <p className="text-sm text-neutral-600">{meta.description}</p>
        <p className="text-xs text-neutral-400">{lessons.length} lessons</p>
      </header>

      {/* Lessons */}
      <div className="space-y-3">
        {lessons.map((lesson) => (
          <LessonCard key={lesson.slug} lesson={lesson} />
        ))}
      </div>

      {lessons.length === 0 && (
        <p className="text-center text-neutral-400 py-12 text-sm">
          No lessons in this category yet — check back soon.
        </p>
      )}
    </div>
  );
}
